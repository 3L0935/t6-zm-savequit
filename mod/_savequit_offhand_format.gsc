// Structural v7 validation of the `offhand` row (research/offhand-capture.md Q6).
// Live feasibility (map registry, give route) belongs to _savequit_offhand::plan.
#include scripts\zm\_savequit_json;

// The three stock offhand classes, in payload order, and the script field that
// holds each identity (_zm_utility.gsc:3213-3345).
classes()
{
    out = [];
    out[0] = "lethal";
    out[1] = "tactical";
    out[2] = "mine";
    return out;
}

// null means unknown (a v1-v6 save); an object carries exactly the three
// classes, each null (no identity) or {id, held, clip, reserve}.
valid(n)
{
    if (!isdefined(n)) return 0;
    if (n.kind == "null") return 1;
    if (n.kind != "object" || n.keys.size != 3) return 0;
    names = classes();
    for (i = 0; i < names.size; i++)
    {
        slot = at(n, names[i]);
        if (!valid_slot(slot)) return 0;
        if (slot.kind == "null") continue;
        // One weapon asset cannot be two offhand classes at once.
        for (j = 0; j < i; j++)
        {
            other = at(n, names[j]);
            if (other.kind != "null" && at(other, "id").value == at(slot, "id").value) return 0;
        }
    }
    return 1;
}

valid_slot(slot)
{
    if (!isdefined(slot)) return 0;
    if (slot.kind == "null") return 1;
    if (slot.kind != "object" || slot.keys.size != 4) return 0;
    id = at(slot, "id"); held = at(slot, "held");
    clip = at(slot, "clip"); reserve = at(slot, "reserve");
    if (!scripts\zm\_savequit_codec::text(id) || !id.value.size) return 0;
    if (!isdefined(held) || held.kind != "bool") return 0;
    if (!scripts\zm\_savequit_codec::natural(clip) || !scripts\zm\_savequit_codec::natural(reserve)) return 0;
    // An identity that is not held carries no ammunition.
    if (held.value == "false" && (clip.value != "0" || reserve.value != "0")) return 0;
    return 1;
}
