// Anchor layout replay: put map-drawn occupants back on the anchors a save
// recorded, BEFORE the stock map links them to their carriers.
//
// The mechanism, map-agnostic:
//   1. move every entity of an occupant (machine, use trigger, bump...) from its
//      current anchor to the saved one, by plain origin/angles writes;
//   2. permute the identity fields among the anchor structs, so the map's own
//      resolver (Die Rise: get_perk_elevator, zm_highrise_elevators.gsc:964-985)
//      later finds each occupant on the saved anchor and links it there.
// Nothing is linked, spawned, deleted or notified here; the stock linkage step
// runs afterwards, once, from the new anchors.
//
// Reuse contract (research/die-rise-step2-design.md, "Reusing the anchor layout
// module"). A map can use this module only when ALL of these hold:
//   - the draw has finished and its result is readable from anchor structs
//     (spec.identity_of(anchor) returns the occupant id sitting there);
//   - the occupants already exist at their anchors and are NOT linked yet:
//     the caller runs inside that pre-linkage window, and each slot names the
//     carrier entity (`parent`) its occupant will later be linked to, so a
//     closed window is detected and refused instead of half-applied;
//   - the stock linkage reads the identity from the anchor structs (so a
//     permutation of those fields is enough to redirect it), and nothing
//     between spawn and linkage cached an origin the move would invalidate;
//   - every part stands at its anchor plus a VERTICAL offset (|dx|, |dy| <= 1):
//     the move is a translation in world axes, never a rotation of an offset.
//     A part with a horizontal offset is refused (the module has no rotation).
// Limits: one occupant per anchor and one anchor per occupant (a bijection);
// `fixed` ids never move; the identity record is opaque and copied as a whole.
//
// spec (spawnstruct):
//   spec.tag          error prefix, e.g. "die-rise"
//   spec.slots[]      .key (string), .anchor (struct), .parent (entity or undefined)
//   spec.occupants[]  .id (string), .parts[] (struct: .ent, .oriented 0/1)
//   spec.fixed[]      ids that must keep their anchor
//   spec.identity_of  fn(anchor) -> id or undefined
//   spec.read_identity  fn(anchor) -> opaque record
//   spec.write_identity fn(anchor, record)
// A layout is layout() below: parallel .ids/.keys arrays (ids[i] sits on keys[i]).

// Layout currently drawn on the anchors. undefined (level.sq_error) unless it
// is a bijection between the spec's occupants and slots.
current(spec)
{
    if (!isdefined(spec) || !isdefined(spec.slots) || !isdefined(spec.occupants))
        return fail(spec, "layout spec incomplete");
    if (spec.slots.size != spec.occupants.size) return fail(spec, "slot count");
    out = layout();
    for (i = 0; i < spec.slots.size; i++)
    {
        slot = spec.slots[i];
        if (!isdefined(slot.anchor) || !isdefined(slot.key)) return fail(spec, "slot without anchor");
        id = [[spec.identity_of]](slot.anchor);
        if (!isdefined(id) || !isdefined(occupant(spec, id))) return fail(spec, "unknown occupant on " + slot.key);
        if (isdefined(key_of(out, id))) return fail(spec, "occupant twice " + id);
        layout_add(out, id, slot.key);
    }
    return out;
}

// Read-only. Checks the target and the window; returns a plan or undefined.
plan(spec, target)
{
    now = current(spec);
    if (!isdefined(now)) return undefined;
    if (!isdefined(target) || target.ids.size != spec.occupants.size) return fail(spec, "target size");
    for (i = 0; i < target.ids.size; i++)
    {
        if (!isdefined(occupant(spec, target.ids[i]))) return fail(spec, "target occupant " + target.ids[i]);
        if (!isdefined(slot(spec, target.keys[i]))) return fail(spec, "target key " + target.keys[i]);
        for (j = 0; j < i; j++)
            if (target.ids[j] == target.ids[i] || target.keys[j] == target.keys[i])
                return fail(spec, "target not a bijection");
    }
    for (i = 0; i < spec.fixed.size; i++)
        if (key_of(now, spec.fixed[i]) != key_of(target, spec.fixed[i]))
            return fail(spec, "fixed occupant moved " + spec.fixed[i]);
    out = spawnstruct();
    out.now = now;
    out.target = target;
    out.moves = [];
    for (i = 0; i < spec.occupants.size; i++)
    {
        o = spec.occupants[i];
        if (!isdefined(o.parts) || !o.parts.size) return fail(spec, "occupant without parts " + o.id);
        from = slot(spec, key_of(now, o.id));
        to = slot(spec, key_of(target, o.id));
        for (p = 0; p < o.parts.size; p++)
        {
            ent = o.parts[p].ent;
            if (!isdefined(ent)) return fail(spec, "missing part of " + o.id);
            // The window is open only while no occupant rides any carrier.
            for (s = 0; s < spec.slots.size; s++)
                if (isdefined(spec.slots[s].parent) && ent islinkedto(spec.slots[s].parent))
                    return fail(spec, "window closed: " + o.id + " already linked");
            if (from.key == to.key) continue;
            dx = ent.origin[0] - from.anchor.origin[0];
            dy = ent.origin[1] - from.anchor.origin[1];
            if (dx * dx > 1 || dy * dy > 1) return fail(spec, "horizontal offset on " + o.id);
        }
        if (from.key == to.key) continue;
        move = spawnstruct();
        move.occupant = o;
        move.from = from;
        move.to = to;
        out.moves[out.moves.size] = move;
    }
    return out;
}

// Applies a plan from plan(). Entities first, identities second, then a
// readback of both. Returns 1, or 0 with level.sq_error.
apply(spec, p)
{
    for (i = 0; i < p.moves.size; i++)
    {
        m = p.moves[i];
        for (j = 0; j < m.occupant.parts.size; j++)
        {
            part = m.occupant.parts[j];
            dz = part.ent.origin[2] - m.from.anchor.origin[2];
            part.ent.origin = lift(m.to.anchor.origin, dz);
            if (part.oriented && isdefined(m.to.anchor.angles)) part.ent.angles = m.to.anchor.angles;
        }
    }
    // Read every record before writing any: a permutation must not read a
    // record it already overwrote.
    records = [];
    for (i = 0; i < spec.slots.size; i++) records[i] = [[spec.read_identity]](spec.slots[i].anchor);
    for (i = 0; i < spec.slots.size; i++)
    {
        id = target_id(p.target, spec.slots[i].key);
        source = slot_index(spec, key_of(p.now, id));
        [[spec.write_identity]](spec.slots[i].anchor, records[source]);
    }
    after = current(spec);
    if (!same_layout(after, p.target)) return refuse(spec, "layout readback");
    for (i = 0; i < p.moves.size; i++)
    {
        m = p.moves[i];
        // The first part stands on its anchor; the others keep their own height.
        if (distancesquared(m.occupant.parts[0].ent.origin, lift(m.to.anchor.origin, 0)) > 1)
            return refuse(spec, "position readback " + m.occupant.id);
    }
    return 1;
}

// A layout is two parallel arrays. Plain arrays with string keys do not survive
// the offline oracle nor a T6Requiem argument copy, so the pair lives in a
// struct.
layout()
{
    out = spawnstruct();
    out.ids = [];
    out.keys = [];
    return out;
}

layout_add(l, id, key)
{
    l.ids[l.ids.size] = id;
    l.keys[l.keys.size] = key;
}

key_of(l, id)
{
    for (i = 0; i < l.ids.size; i++)
        if (l.ids[i] == id) return l.keys[i];
    return undefined;
}

same_layout(a, b)
{
    if (!isdefined(a) || !isdefined(b) || a.ids.size != b.ids.size) return 0;
    for (i = 0; i < a.ids.size; i++)
    {
        other = key_of(b, a.ids[i]);
        if (!isdefined(other) || other != a.keys[i]) return 0;
    }
    return 1;
}

lift(origin, dz)
{
    return (origin[0], origin[1], origin[2] + dz);
}

occupant(spec, id)
{
    for (i = 0; i < spec.occupants.size; i++)
        if (spec.occupants[i].id == id) return spec.occupants[i];
    return undefined;
}

slot(spec, key)
{
    if (!isdefined(key)) return undefined;
    for (i = 0; i < spec.slots.size; i++)
        if (spec.slots[i].key == key) return spec.slots[i];
    return undefined;
}

slot_index(spec, key)
{
    for (i = 0; i < spec.slots.size; i++)
        if (spec.slots[i].key == key) return i;
    return -1;
}

target_id(target, key)
{
    for (i = 0; i < target.keys.size; i++)
        if (target.keys[i] == key) return target.ids[i];
    return undefined;
}

// apply() reports 0, never undefined, so callers can test it directly.
refuse(spec, message)
{
    fail(spec, message);
    return 0;
}

fail(spec, message)
{
    tag = "layout";
    if (isdefined(spec) && isdefined(spec.tag)) tag = spec.tag;
    level.sq_error = tag + ": " + message;
    return undefined;
}
