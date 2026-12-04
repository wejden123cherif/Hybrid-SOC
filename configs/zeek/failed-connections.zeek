# Reconstructed reference policy: rolling failed connection count.
@load base/frameworks/notice
@load base/protocols/conn

module LocalNIDS;

export {
    redef enum Notice::Type += { Excessive_Failed_Connections };
    const threshold: count = 15 &redef;
    const window: interval = 30secs &redef;
}

global attempts: table[addr] of vector of time &write_expire=30secs;

event Conn::log_conn(rec: Conn::Info)
    {
    if ( ! rec?$conn_state || (rec$conn_state != "S0" && rec$conn_state != "REJ") )
        return;
    local src = rec$id$orig_h;
    local now = network_time();
    local recent: vector of time = vector();
    if ( src in attempts )
        for ( i in attempts[src] )
            if ( now - attempts[src][i] <= window )
                recent[|recent|] = attempts[src][i];
    recent[|recent|] = now;
    attempts[src] = recent;
    if ( |recent| > threshold )
        NOTICE([$note=Excessive_Failed_Connections,
                $msg=fmt("Excessive failed connections from %s", src),
                $src=src, $identifier=fmt("%s", src), $suppress_for=30secs]);
    }
