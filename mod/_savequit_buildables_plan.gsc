// All discovery and refusal decisions precede the first player mutation.
#include scripts\zm\_savequit_json;

prepare(plan, payload, player)
{
    plan.buildable_tables = []; plan.buildable_carried = [];
    if (!scripts\zm\_savequit_codec::valid("optional_buildables", payload)) return fail("restore: invalid buildables");
    graph = scripts\zm\_savequit_buildables_graph::discover();
    plan.buildable_graph = graph;
    if (!scripts\zm\_savequit_buildables_power::check(plan, payload, graph, player)) return undefined;
    if (payload.kind == "null")
    {
        note(plan, "buildable-table:missing", "legacy");
        return 1;
    }
    tables = at(payload, "tables");
    for (i = 0; i < tables.items.size; i++)
    {
        row = tables.items[i]; id = at(row, "id").value;
        node = scripts\zm\_savequit_buildables_graph::find(graph, id);
        reason = scripts\zm\_savequit_buildables_graph::reason(graph, node);
        if (reason.size) { note(plan, reason, id); continue; }
        if (node.stub.equipname == "powerswitch") continue;
        if (node.stub.equipname == "sq_common")
        { note(plan, "buildable-table:quest-unsupported", id); continue; }
        reason = scripts\zm\_savequit_buildables_replay::ready(node.stub, row, player);
        // A table-level exclusion must not poison the transaction error channel.
        level.sq_error = "";
        if (reason.size) { note(plan, reason, id); continue; }
        entry = spawnstruct(); entry.node = node; entry.row = row;
        entry.frozen = scripts\zm\_savequit_buildables_replay::frozen(node.stub);
        plan.buildable_tables[plan.buildable_tables.size] = entry;
        note(plan, "buildable-table:approximate", id);
    }
    carried = at(payload, "carried");
    scripts\zm\_savequit_buildables_carried::prepare(plan, carried, player);
    return 1;
}

note(plan, key, context)
{
    scripts\zm\_savequit_buildables_report::note(plan.report, key, context);
}

apply(plan, player)
{
    graph = scripts\zm\_savequit_buildables_graph::discover();
    for (i = 0; i < plan.buildable_tables.size; i++)
    {
        entry = plan.buildable_tables[i];
        node = scripts\zm\_savequit_buildables_graph::find(graph, entry.node.id);
        if (scripts\zm\_savequit_buildables_graph::reason(graph, node).size || node.stub != entry.node.stub)
            return scripts\zm\_savequit_buildables_replay::failed();
        if (!scripts\zm\_savequit_buildables_replay::frozen_equal(entry.frozen)) return scripts\zm\_savequit_buildables_replay::failed();
        if (!scripts\zm\_savequit_buildables_replay::apply(plan.buildable_tables[i], player)) return undefined;
    }
    return scripts\zm\_savequit_buildables_carried::apply(plan, player);
}
