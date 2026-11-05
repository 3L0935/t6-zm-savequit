// Power owns powerswitch. Resolve all table conflicts before any mutation.
#include scripts\zm\_savequit_json;

check(plan, payload, graph, player)
{
    plan.power_table = undefined;
    power = plan.power;
    transit = getdvar("mapname") == "zm_transit";
    if (power.keys.size && transit)
    {
        live = scripts\zm\_savequit_transit::live_power();
        if (!isdefined(live)) return conflict("buildable-table:power-conflict");
        if (at(power, "model").value != at(live, "model").value || at(power, "version").value != at(live, "version").value)
            return conflict("buildable-table:power-model-mismatch");
        if (!scripts\zm\_savequit_transit::validate_power(power)) return conflict("buildable-table:power-conflict");
    }
    if (power.keys.size && !transit && !scripts\zm\_savequit_power::is_generic(power))
        return conflict("buildable-table:power-model-mismatch");
    for (i = 0; i < graph.nodes.size; i++)
    {
        node = graph.nodes[i];
        if (node.stub.equipname != "powerswitch") continue;
        if (scripts\zm\_savequit_buildables_graph::reason(graph, node).size) return conflict("buildable-table:power-conflict");
    }
    if (transit && !graph.complete) return conflict("buildable-table:power-conflict");
    if (payload.kind == "null") return 1;
    tables = at(payload, "tables"); found = 0;
    for (i = 0; i < tables.items.size; i++)
    {
        row = tables.items[i];
        node = scripts\zm\_savequit_buildables_graph::find(graph, at(row, "id").value);
        power_id = getsubstr(at(row, "id").value, 0, 12) == "powerswitch@";
        if (!power_id && (!isdefined(node) || node.stub.equipname != "powerswitch")) continue;
        found++;
        if (!transit || !power.keys.size || !isdefined(node)) return conflict("buildable-table:power-conflict");
        if (!isdefined(scripts\zm\_savequit_buildables_preflight::check(node.stub, row))) return conflict("buildable-table:power-conflict");
        if (at(power, "model").value != "transit.switch") return conflict("buildable-table:power-conflict");
        desired = at(at(power, "data"), "state").value;
        if (desired == "unbuilt" && at(row, "state").value != "none") return conflict("buildable-table:power-conflict");
        if (desired != "unbuilt" && at(row, "state").value != "complete") return conflict("buildable-table:power-conflict");
        current = scripts\zm\_savequit_buildables_capture::table(node.stub, node.id);
        // A conformant ledger must already have conformant physical counts.
        if (scripts\zm\_savequit_transit_power::state_name() == desired && (!scripts\zm\_savequit_buildables_replay::same_counts(at(current, "counts"), at(row, "counts")) || at(current, "state").value != at(row, "state").value))
            return conflict("buildable-table:power-conflict");
        entry = spawnstruct(); entry.node = node; entry.row = row;
        plan.power_table = entry;
        scripts\zm\_savequit_buildables_plan::note(plan, "buildable-table:approximate", node.id);
    }
    if (transit && power.keys.size && at(power, "model").value == "transit.switch" && found != 1) return conflict("buildable-table:power-conflict");
    return 1;
}

conflict(key)
{
    return fail(key + ": " + level.sq_error);
}

verify(plan)
{
    if (!isdefined(plan.power_table)) return 1;
    entry = plan.power_table;
    graph = scripts\zm\_savequit_buildables_graph::discover();
    node = scripts\zm\_savequit_buildables_graph::find(graph, entry.node.id);
    if (scripts\zm\_savequit_buildables_graph::reason(graph, node).size || node.stub != entry.node.stub) return scripts\zm\_savequit_buildables_replay::failed();
    actual = scripts\zm\_savequit_buildables_capture::table(entry.node.stub, entry.node.id);
    if (!isdefined(actual) || !scripts\zm\_savequit_buildables_replay::same_counts(at(actual, "counts"), at(entry.row, "counts")) || at(actual, "state").value != at(entry.row, "state").value)
        return scripts\zm\_savequit_buildables_replay::failed();
    if (at(entry.row, "state").value == "complete")
        if (!isdefined(node.stub.built) || !node.stub.built || !isdefined(node.stub.buildablezone.built) || !node.stub.buildablezone.built)
            return scripts\zm\_savequit_buildables_replay::failed();
    return 1;
}
