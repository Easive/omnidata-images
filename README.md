# omnidata-images

Imagens de contêiner da plataforma Omnidata, construídas por nós a partir das releases e imagens base **oficiais** de cada projeto e publicadas em `ghcr.io/easive/<componente>`. Não usamos imagens prontas de fornecedores terceiros (ex.: Bitnami), para não depender da disponibilidade delas.

## Estrutura

```
images/<componente>/Dockerfile   # base oficial fixada por digest
images/<componente>/VERSION      # versão upstream; vira a tag da imagem
scripts/check-registry.sh        # guarda de registry (CI daqui e dos outros repositórios)
tests/                           # testes do guarda
```

| Branch | Tag publicada |
|---|---|
| `develop` | `ghcr.io/easive/<componente>:dev-<commit>` |
| `release` | `ghcr.io/easive/<componente>:<versão>-rc` |
| `main` | `ghcr.io/easive/<componente>:<versão>` |

Cada publicação passa por scan de vulnerabilidades (Trivy, falha em HIGH/CRITICAL com correção), gera SBOM SPDX e é assinada com cosign (keyless, OIDC do GitHub Actions); o SBOM vai como attestation.

## Componentes

| Componente | Origem oficial |
|---|---|
| `otel-collector` | ghcr.io/open-telemetry/opentelemetry-collector-releases/opentelemetry-collector-contrib |
| `valkey` | docker.io/valkey/valkey |
| `postgresql`, `cloudnative-pg` | ghcr.io/cloudnative-pg |
| `keda`, `keda-metrics-apiserver`, `keda-admission-webhooks` | ghcr.io/kedacore |
| `openbao` | docker.io/openbao/openbao |
| `kafka` | docker.io/apache/kafka |
| `apisix`, `apisix-dashboard` | docker.io/apache |
| `prometheus` | docker.io/prom/prometheus |

Pendentes (#142): Strimzi (publicado só em quay.io, host fora da rede liberada) e Argo CD (idem), além do Prometheus Operator, se for usado.

## Guarda de registry nos outros repositórios

```bash
scripts/check-registry.sh <caminhos>            # só aceita ghcr.io/easive/ em image:/repository:
scripts/check-registry.sh --builder images      # FROM fixado por digest e sem Bitnami
```

Os repositórios de chart e gitops devem rodar o modo padrão no CI.

## Adicionar ou atualizar um componente

1. Crie `images/<componente>/{Dockerfile,VERSION}` com a base oficial fixada por digest (`FROM <oficial>:<tag>@sha256:...`).
2. Abra PR para `develop`; o CI valida o guarda, o hadolint, o build e o scan.
3. O Renovate propõe as atualizações de tag e digest. Para uma atualização manual, mude tag, digest e `VERSION` juntos.

## Resposta a CVE

1. O scan do CI (ou um alerta do Renovate/GitHub) aponta a CVE e a imagem afetada.
2. Se há versão upstream corrigida, atualize tag, digest e `VERSION` (PR `fix(<componente>): bump to <versão>`), e promova develop → release → main.
3. Sem correção upstream, avalie a exploração no nosso uso; só então registre uma exceção (arquivo `.trivyignore` do componente, com CVE, justificativa e prazo de revisão).
4. Depois da publicação, atualize a tag nos charts e no gitops.
