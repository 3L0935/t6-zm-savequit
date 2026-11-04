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
