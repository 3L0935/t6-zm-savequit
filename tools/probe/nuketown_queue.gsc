// Isolated model only: no engine scheduling, entity mutation, or stock calls.
rebuild(machines)
{
    plan = spawnstruct();
    plan.queue = [];
    plan.landed = [];
    for (i = 0; i < machines.size; i++)
    {
        if (machines[i].landed)
            plan.landed[plan.landed.size] = machines[i];
        else
            plan.queue[plan.queue.size] = machines[i];
    }
    return plan;
}

deliver(plan, index)
{
    if (index < 0 || index >= plan.queue.size) return undefined;
    machine = plan.queue[index];
    remaining = [];
    for (i = 0; i < plan.queue.size; i++)
        if (i != index) remaining[remaining.size] = plan.queue[i];
    plan.queue = remaining;
    plan.landed[plan.landed.size] = machine;
    return machine;
}

// Discrete lifecycle model: effects are observable markers, not engine calls.
initialize(machines, owner)
{
    state = spawnstruct();
    state.owner = owner;
    state.turn_perks_on = 1;
    state.vehicle = 1;
    state.machines = machines;
    state.events = [];
    for (i = 0; i < machines.size; i++)
    {
        machines[i].initialized = 1;
        machines[i].trigger_on = 0;
        machines[i].blocker = "present";
        machines[i].elevated = 1;
        machines[i].landings = 0;
    }
    return state;
}

land(state, machine, owner)
{
    machine.landings++;
    machine.elevated = 0;
    machine.trigger_on = 1;
    if (machine.id == 0) machine.blocker = "hidden";
    else machine.blocker = "deleted";
    machine.position_offset_applied = 1;
    machine.machine_notify = 1;
    machine.level_notify = 1;
    machine.landing_fx = 1;
    machine.vehicle_path = 1;
    if (machine.id == 0) machine.revive_state = 1;
    event = spawnstruct();
    event.id = machine.id;
    event.owner = owner;
    state.events[state.events.size] = event;
}

replay(state, plan)
{
    for (i = 0; i < plan.landed.size; i++)
        land(state, plan.landed[i], "restore");
}

step(state, plan, owner, index)
{
    machine = deliver(plan, index);
    if (isdefined(machine)) land(state, machine, owner);
}
