"""Reference model of the probe's edge machine, mirrored by _sq_input_edges.gsc.

Deliberately dumb: same order of operations as the GSC source, so a divergence
in the translated source is a real divergence, not a rounding difference.
"""


def edges_init():
    return [-1, 0, 0, 0, 0, 0, 0, ""]


def edges_step(st, value):
    event = ""
    if st[0] == -1:
        st[0] = value
        event = "init"
    elif value != st[0]:
        if value == 1:
            st[2] += 1
            event = "down"
        else:
            st[3] += 1
            st[6] = st[1]
            if st[1] > st[4]:
                st[4] = st[1]
            event = "up"
        st[0] = value
    if value == 1:
        st[1] += 1
        st[5] += 1
    else:
        st[1] = 0
    st[7] = event
    return st


def run(series):
    st = edges_init()
    events = []
    for index, value in enumerate(series):
        st = edges_step(st, value)
        if st[7]:
            events.append({"index": index, "event": st[7]})
    return {"events": events, "stats": st[:7]}
