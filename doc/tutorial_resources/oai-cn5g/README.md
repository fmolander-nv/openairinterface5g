# ATB1.3 CN5G lab configuration

The standard and positioning Compose files share the subscriber database seed,
IMS accounts and network function configuration in this directory.

## Subscribers

The ATB1.2 lab set contains 114 matching authentication, session and IMS
records. IMS accepts UDP and TCP. The SQL seed keeps the four original w52
addresses at `10.0.0.2`–`10.0.0.5` and assigns the other 110 records
`10.0.0.6`–`10.0.0.115`. This replaces duplicate addresses outside the
configured `oai` subnet. The SMF defaults to local subscription information,
so the database addresses and session rates may differ from live allocations.

MySQL loads `database/oai_db.sql` when initializing an empty database.
Existing databases require a separate migration. Keep existing authentication
sequence numbers and back up the database before migrating. Use the supplied
test credentials only in an isolated lab.

## UPF and logs

The UPF requests two N3 receive threads and two downlink TUN queues. The w52
UE MTU remains 1400. Network functions default to `info` logging.

From this directory, run `./getLogs.sh` for the standard deployment or
`./getLogs.sh docker-compose-positioning.yaml` for positioning. The script
uses the container names shared with the Compose service names. It writes a
private `l2plusLogs-*.tgz` archive with one log per service. A missing
container produces a nonzero exit status and an error in the archive while
preserving the available logs. Treat archives as sensitive lab data.
