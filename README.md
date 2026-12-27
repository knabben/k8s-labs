# Kubernetes Labs

This repo started in 2020 as Kubernetes study notes. It is being revived for
2027 around one question: what changes in Kubernetes when the workload is an AI
agent or a model? The work is hands-on labs and deep dives into runtimes,
sandboxes, networking and scheduling.

## Labs

`labs/` holds the new work. Each lab has its own folder and README, covers one
topic and runs on a single machine.

| Lab | Topic | Status |
| --- | --- | --- |
| gVisor | One image on runc and runsc | Coming soon |

## Certification archive

> **Deprecated.** Kept for reference, not maintained or linted.

[certification/](certification/README.md) holds the original content of this
repo: CKS study notes and manifests, notes on networking, storage and
scheduling, and scripts that build a cluster by hand. It targets older
Kubernetes versions.

## Agents and Kubernetes

An agent is a process that calls a model to decide what to do, then calls tools,
reads files and talks to other agents. Platforms run many of them per node,
suspend and resume them constantly, and treat their code as untrusted.

On Kubernetes this has produced two ways to map agents onto Pods. In the
warm-pool model, one Pod runs one agent and a controller hands out pre-started
Pods (Agent Sandbox). In the envelope model, one long-lived Pod hosts many
agents, each in its own sandbox (Agent Substrate, KEP-5972). Networking splits
into two tiers: node confinement, where agents get no Pod IP and no direct route
out, and an off-host tier for policy, credentials and gateways, which SIG
Network is consolidating under Gateway API as GAIA. These patterns follow
Antonio Ojea's "Kubernetes Networking for the Agentic Era", a follow-up to
[CNCF Maintainer Summit #126](https://github.com/cncf/maintainer-summit/discussions/126).

The projects below are grouped by those layers. In each section, projects
governed by the Kubernetes community, the CNCF or another open foundation come
first.

- [Upstream Kubernetes work](#upstream-kubernetes-work)
- [Isolation runtimes](#isolation-runtimes)
- [Agent lifecycle: warm pools and envelope Pods](#agent-lifecycle-warm-pools-and-envelope-pods)
- [Node networking](#node-networking)
- [Gateways and policy](#gateways-and-policy)
- [Identity, credentials and observability](#identity-credentials-and-observability)
- [Agent frameworks, protocols and MCP](#agent-frameworks-protocols-and-mcp)
- [Inference serving](#inference-serving)
- [Scheduling and accelerators](#scheduling-and-accelerators)
- [Models, caches and state](#models-caches-and-state)
- [AI for operating Kubernetes](#ai-for-operating-kubernetes)
- [Benchmarks, conformance and CI](#benchmarks-conformance-and-ci)

### Upstream Kubernetes work

- [KEP-6313: Network Isolated Pods](https://github.com/kubernetes/enhancements/issues/6313):
  `spec.podNetwork: Isolated` starts a Pod loopback-only, with no CNI call and
  no Pod IP.
- [KEP-5972: Dynamic Containers](https://github.com/kubernetes/enhancements/blob/master/keps/sig-node/5972-dynamic-containers/README.md):
  SIG Node work toward isolated containers inside an envelope Pod.
- [KEP-5823: Pod-level checkpoint/restore](https://github.com/kubernetes/enhancements/blob/master/keps/sig-node/5823-pod-level-checkpoint-restore/README.md):
  checkpoint a whole Pod and restore it from that checkpoint.
- [KEP-4317: Pod Certificates](https://github.com/kubernetes/enhancements/issues/4317):
  workload certificates for Pods; open question on keeping them out of untrusted
  sandboxes.
- [KEP-4817: DRA resource claim status](https://github.com/kubernetes/enhancements/issues/4817):
  standard network interface data on resource claims.

### Isolation runtimes

- [gVisor](https://github.com/gvisor/gvisor): application kernel that sandboxes
  containers and can checkpoint and restore a sandbox's memory.
- [Kata Containers](https://github.com/kata-containers/kata-containers):
  containers that run inside lightweight VMs.
- [containerd](https://github.com/containerd/containerd): CNCF container runtime
  that hosts gVisor and Kata through runtime shims.
- [CRI-O](https://github.com/cri-o/cri-o): CNCF implementation of the Kubernetes
  Container Runtime Interface.
- [Confidential Containers](https://github.com/confidential-containers/confidential-containers):
  runs Pods inside hardware trusted execution environments.
- [Cloud Hypervisor](https://github.com/cloud-hypervisor/cloud-hypervisor):
  virtual machine monitor used by Kata and agent platforms for microVMs.
- [Firecracker](https://github.com/firecracker-microvm/firecracker): microVM
  monitor for fast, minimal VMs.

### Agent lifecycle: warm pools and envelope Pods

- [Agent Sandbox](https://github.com/kubernetes-sigs/agent-sandbox): SIG Apps
  API for Sandbox, SandboxTemplate, SandboxClaim and SandboxWarmPool; the
  warm-pool model.
- [Agent Substrate](https://github.com/agent-substrate/substrate): CNCF project
  that runs agents as actors inside worker Pods, snapshots them between turns
  and resumes them on any worker; the envelope model.
- [OpenShell](https://github.com/ai-openshell/openshell): CNCF project that
  enforces policy on the files, network, credentials and model endpoints an
  agent can reach.
- [CRIU](https://github.com/checkpoint-restore/criu): checkpoint and restore for
  Linux processes, used for container checkpointing in Kubernetes.
- [checkpointctl](https://github.com/checkpoint-restore/checkpointctl): inspects
  container checkpoints.

### Node networking

The node tier confines each agent, attaches its identity and tunnels its traffic
to the gateway tier.

- [DRANET](https://github.com/kubernetes-sigs/dranet): SIG Network driver that
  delivers network interfaces through Dynamic Resource Allocation.
- [NRI](https://github.com/containerd/nri): Node Resource Interface, the runtime
  hook node drivers use to set up isolated Pods.
- [Cilium](https://github.com/cilium/cilium): CNCF eBPF networking, security and
  observability.
- [OVN-Kubernetes](https://github.com/ovn-kubernetes/ovn-kubernetes): OVN and
  OVS based networking for Kubernetes.
- [Calico](https://github.com/projectcalico/calico): networking and network
  policy for Kubernetes.
- [agents.net](https://github.com/aojea/agents.net): prototype of the two-tier
  model with a userspace network stack, tested on runc, gVisor and microVMs.

### Gateways and policy

The off-host tier holds L7 policy, credentials and routing. GAIA (Gateway for AI
and Agents) is the proposal to bring these APIs together under Gateway API.

- [Gateway API](https://github.com/kubernetes-sigs/gateway-api): the Kubernetes
  routing API every project here builds on.
- [Gateway API Inference Extension](https://github.com/kubernetes-sigs/gateway-api-inference-extension):
  InferencePool backends and an endpoint picker that routes by model server
  cache and queue state.
- [kube-agentic-networking](https://github.com/kubernetes-sigs/kube-agentic-networking):
  XAccessPolicy for agent, tool and LLM traffic, including MCP tool allowlists.
- [AI Gateway WG](https://github.com/kubernetes-sigs/ai-gateway): working group
  proposals for token rate limits, access control, payload processing and
  caching.
- [Envoy Gateway](https://github.com/envoyproxy/gateway): Envoy managed as a
  Gateway API implementation.
- [Istio](https://github.com/istio/istio): CNCF service mesh and Gateway API
  implementation.
- [kgateway](https://github.com/kgateway-dev/kgateway): CNCF Envoy-based gateway
  with AI routing and Inference Extension support.
- [agentgateway](https://github.com/agentgateway/agentgateway): Linux Foundation
  proxy for MCP, A2A and LLM traffic.
- [Agent Router](https://github.com/theagentrouter/agent-router): formerly Envoy
  AI Gateway; access to model providers on top of Envoy Gateway.
- [Agent Mesh](https://github.com/google/agentmesh): mesh networking and
  security for agents using A2A and MCP.

### Identity, credentials and observability

- [SPIFFE](https://github.com/spiffe/spiffe): CNCF standard for workload
  identity.
- [SPIRE](https://github.com/spiffe/spire): SPIFFE implementation that issues
  short-lived identities, the pattern agent platforms use to keep secrets out of
  sandboxes.
- [OpenTelemetry semantic conventions](https://github.com/open-telemetry/semantic-conventions):
  shared telemetry names, including the GenAI and agent conventions.
- [Cedar](https://github.com/cedar-policy/cedar): policy language used by
  OpenShell for agent rules.
- [OpenLLMetry](https://github.com/traceloop/openllmetry): OpenTelemetry tracing
  for LLM and agent applications.
- [DCGM Exporter](https://github.com/NVIDIA/dcgm-exporter): GPU metrics for
  Prometheus.

### Agent frameworks, protocols and MCP

- [MCP Lifecycle Operator](https://github.com/kubernetes-sigs/mcp-lifecycle-operator):
  kubernetes-sigs operator to deploy and roll out MCP servers declaratively.
- [kagent](https://github.com/kagent-dev/kagent): CNCF framework for running
  agents on Kubernetes.
- [kmcp](https://github.com/kagent-dev/kmcp): CLI and controller to build, test
  and deploy MCP servers.
- [Dapr Agents](https://github.com/dapr/dapr-agents): durable agent workflows on
  the CNCF Dapr runtime.
- [A2A](https://github.com/a2aproject/A2A): Linux Foundation protocol for
  agent-to-agent communication.
- [Kubernetes MCP Server](https://github.com/containers/kubernetes-mcp-server):
  MCP server for working with Kubernetes and OpenShift clusters.
- [ToolHive](https://github.com/stacklok/toolhive): runs MCP servers in isolated
  containers, with a Kubernetes operator.
- [agentregistry](https://github.com/agentregistry-dev/agentregistry): registry
  for agents, MCP servers and skills.
- [mecatl](https://github.com/stacklok/mecatl): agent harness with durable state
  that runs the same loop locally or on Kubernetes.

### Inference serving

What agents call. The usual stack is a platform on top, a distributed scheduler,
and vLLM as the engine.

- [LeaderWorkerSet](https://github.com/kubernetes-sigs/lws): kubernetes-sigs API
  for multi-node and disaggregated serving.
- [KServe](https://github.com/kserve/kserve): CNCF inference platform with
  LLMInferenceService.
- [llm-d](https://github.com/llm-d/llm-d): CNCF distributed inference with
  cache-aware routing and split prefill and decode.
- [KAITO](https://github.com/kaito-project/kaito): CNCF operator that provisions
  GPU nodes and deploys models.
- [Kthena](https://github.com/volcano-sh/kthena): Volcano's Kubernetes-native
  model serving.
- [vLLM](https://github.com/vllm-project/vllm): the LLM inference engine most
  Kubernetes serving stacks run.
- [AIBrix](https://github.com/vllm-project/aibrix): vLLM building blocks for
  Kubernetes, such as LoRA management and LLM-aware autoscaling.
- [vLLM Production Stack](https://github.com/vllm-project/production-stack):
  vLLM's reference cluster deployment.
- [Dynamo](https://github.com/ai-dynamo/dynamo): NVIDIA's distributed inference
  framework.

### Scheduling and accelerators

- [Kueue](https://github.com/kubernetes-sigs/kueue): job queueing and quota from
  WG Batch.
- [JobSet](https://github.com/kubernetes-sigs/jobset): one API for a group of
  related jobs.
- [DRA Driver for NVIDIA GPUs](https://github.com/kubernetes-sigs/dra-driver-nvidia-gpu):
  Dynamic Resource Allocation for NVIDIA GPUs.
- [Node Feature Discovery](https://github.com/kubernetes-sigs/node-feature-discovery):
  labels nodes with their hardware features.
- [Volcano](https://github.com/volcano-sh/volcano): CNCF batch scheduler with
  gang scheduling.
- [HAMi](https://github.com/Project-HAMi/HAMi): CNCF GPU sharing and slicing
  between Pods.
- [KAI Scheduler](https://github.com/kai-scheduler/KAI-Scheduler): scheduler for
  large AI clusters, including GPU fractions.
- [NVIDIA GPU Operator](https://github.com/NVIDIA/gpu-operator): manages
  drivers, device plugin and monitoring on GPU nodes.

### Models, caches and state

- [ModelPack](https://github.com/modelpack/model-spec): CNCF standard for
  packaging models as OCI artifacts.
- [KitOps](https://github.com/kitops-ml/kitops): CNCF tool that packages models,
  datasets and config as OCI artifacts.
- [Dragonfly](https://github.com/dragonflyoss/dragonfly): CNCF peer-to-peer
  distribution for images and model weights.
- [Fluid](https://github.com/fluid-cloudnative/fluid): CNCF dataset caching and
  acceleration.
- [LMCache](https://github.com/LMCache/LMCache): KV cache layer shared across
  vLLM instances.

### AI for operating Kubernetes

- [K8sGPT](https://github.com/k8sgpt-ai/k8sgpt): CNCF tool that scans clusters
  and explains problems.
- [HolmesGPT](https://github.com/HolmesGPT/holmesgpt): CNCF SRE agent that
  investigates alerts.
- [kubectl-ai](https://github.com/gke-labs/kubectl-ai): terminal assistant that
  turns requests into kubectl actions.

### Benchmarks, conformance and CI

- [Kubernetes AI Conformance](https://github.com/cncf/k8s-ai-conformance): CNCF
  certification for AI platforms on Kubernetes.
- [inference-perf](https://github.com/kubernetes-sigs/inference-perf): GenAI
  inference benchmarking.
- [devops-bench](https://github.com/kubernetes-sigs/devops-bench): benchmark of
  how well agents and models do DevOps tasks.
- [KWOK](https://github.com/kubernetes-sigs/kwok): simulates thousands of nodes
  for density and scale tests.
- [perf-tests](https://github.com/kubernetes/perf-tests): Kubernetes scalability
  tests and benchmarks.
- [Prow](https://github.com/kubernetes-sigs/prow): the CI system behind upstream
  Kubernetes.
- [signalhound](https://github.com/kubernetes-sigs/signalhound): summarizes
  failures and flakes from Kubernetes TestGrid.

## Linting

`make lint` runs markdownlint and ShellCheck, the same checks as CI.

## License

[Apache 2.0](LICENSE)
