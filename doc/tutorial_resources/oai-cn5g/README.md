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

## Optional CPU affinity for physical-RU deployments

Select one override alongside the base Compose file. Running the base file
alone leaves CPU placement to the host. The overrides set only `cpuset`.
They limit which logical CPUs containers may use and do not reserve those
CPUs exclusively.

| Services | GH200 | DGX Spark | Optional environment variable |
|---|---|---|---|
| MySQL, IMS, UDR, UDM, AUSF, NRF, AMF, SMF | 41 | 11 | `CN5G_CONTROL_CPUSET` |
| UPF | 42–44 | 12–14 | `CN5G_UPF_CPUSET` |
| External data network | 45 | 2–3 | `CN5G_EXT_DN_CPUSET` |

GH200 uses the ATB1.2 CN5G mapping. DGX Spark follows the 20-CPU multicell
lab layout, with IMS grouped with the control services.
For one gNB, use the [DGX Spark single-cell override](../../Aerial_FAPI_Split_Tutorial.md#dgx-spark-single-cell-cpu-affinity)
to select CPUs 16–19 with polling on 19.
For two gNBs, use the [DGX Spark multicell override](../../Aerial_FAPI_Split_Tutorial.md#dgx-spark-multicell-cpu-affinity)
to select CPUs 16–17 and 18–19 with poll cores 17 and 19.
The ASET simulator layouts also share CPUs with these defaults. Check the
host's allowed CPU list and other workloads before using either mapping.

From this directory, choose the platform and inspect the merged settings
before starting the core. Keep the same file pair for subsequent commands.

```bash
platform=dgx-spark  # or gh200
base=docker-compose.yaml
override=docker-compose.$platform.yaml
docker compose -f "$base" -f "$override" config --quiet
docker compose -f "$base" -f "$override" config | grep cpuset
docker compose -f "$base" -f "$override" up -d
docker inspect --format '{{.Name}} {{.HostConfig.CpusetCpus}}' mysql oai-upf oai-ext-dn
```

For positioning, set `base=docker-compose-positioning.yaml`. The additional
LMF service keeps its default scheduling. To remove affinity, run
`docker compose -f "$base" up -d` without an override. Changing CPU sets can
recreate containers. Preserve any live subscriber state before redeploying.
