# Próximos passos — revisão de execução (2026-12-17)

Este documento registra o resultado da rodada de revisão dos 5 labs em Docker e o que
ficou pendente. O Lab 04 está com alterações locais não commitadas; os demais estão limpos.

## Resultado da rodada

| Lab | Execução | Resultado | Estado do repo |
|---|---|---|---|
| 01 — AWS API local | `make up` + `make test` (Compose) | ✅ 9 testes passaram; `make down` limpo | limpo |
| 02 — Lakehouse | `make up` + `make test` | ✅ 6 testes passaram | limpo |
| 03 — Spark / EMR local | `make up` + `make test` | ✅ 2 testes passaram | limpo (fix de cleanup commitado) |
| 04 — Airflow | `make up` + `make test` | ❌ scheduler instável; 3 testes falharam | **WIP não commitado** |
| 05 — MCP agents | `make test` | ✅ 12 testes passaram após correção de schema | limpo (fix commitado) |

### Correções já commitadas nesta rodada

- **Lab 05** (`58abed9`): ferramentas MCP eram registradas via `**kwargs`, expondo schema
  errado (`{"kwargs": string}`). Foram trocadas por wrappers explícitos com parâmetros
  reais; `git_recent_commits` limita `count` a 1..50; teste de schema adicionado.
- **Lab 03** (`d981e1f`): `down.sh` agora remove o namespace `spark-operator` no teardown.

## Lab 04 — pendências (prioridade)

Arquivos modificados localmente (não commitados):

- `dags/dataops_daily_pipeline.py`
- `dbt/dbt_project.yml`
- `helm/airflow-values.yaml`
- `scripts/down.sh`
- `scripts/up.sh`
- `tests/conftest.py`
- `tests/test_airflow.py`

### O que já foi ajustado no WIP

1. **Catchup perigoso:** `catchup=True` com `start_date=2025-01-01` agendou centenas de
   runs ao desbloquear a DAG. Alterado para `catchup=False` e
   `is_paused_upon_creation=False`; `up.sh` aguarda a DAG aparecer e executa
   `airflow dags unpause`.
2. **Cleanup travando:** `down.sh` bloqueava em `kubectl delete pvc` porque pods worker
   do KubernetesExecutor seguravam os PVCs. Alterado para forçar delete dos pods,
   `--wait=false` em PVC/namespace e aguardar o namespace sumir (máx. 60s), removendo
   também ConfigMaps. Validado: `make down` retornou 0 e o namespace sumiu.
3. **Backfill falso-positivo:** `test_backfill_three_days` checava apenas o código de
   saída de `backfill create`; os runs ficavam `queued`. O teste agora faz polling de
   `airflow dags list-runs -o json` até os 3 runs (`2025-01-01..03`) ficarem `success`
   e verifica os Parquet em `/lab/data/<ds>/curated/orders.parquet`.
4. **PodTemplate customizado:** o `podTemplate` manual substituía o template padrão do
   chart e omitia configuração obrigatória dos workers (configmap/Execution API URL),
   causando pods worker tentando `http://localhost:8080/execution/`. Removido; agora o
   chart usa `workers.kubernetes.extraVolumes/extraVolumeMounts` e `extraEnv` para
   montar `/lab/dags` e `/lab`, com `DBT_TARGET_PATH`/`DBT_LOG_PATH`.
5. **DAG `test`/`tasks test`:** os testes chamavam `airflow dags test` e
   `airflow tasks test`, que deixam TaskInstances fora do executor e alimentam o crash
   do scheduler. O teste de fluxo agora usa `airflow dags trigger` + polling; o teste de
   quality gate usa `dbt build`/`dbt test` direto via `kubectl exec`.

### Bloqueios ainda abertos

1. **Scheduler crashloop (`DetachedInstanceError`)** — mesmo após remover o podTemplate
   customizado, o scheduler do Airflow 3.2.2 cai em
   `adopt_or_reset_orphaned_tasks` com
   `sqlalchemy.orm.exc.DetachedInstanceError: Parent instance <TaskInstance> is not bound
   to a Session`. O pod fica `Error`/restart e os comandos `kubectl exec` falham durante
   o restart, gerando `JSONDecodeError`/`container not found` nos testes.
   - Verificar primeiro se os worker pods criados pelo `dags trigger` concluem e se o
     scheduler ainda crasha sem tasks órfãs (namespace/DB limpos).
   - Investigar bug do Airflow 3.2.2 / chart 1.22.0; opções: testar imagem
     `apache/airflow:3.4.1` (imagem disponível, chart ainda declara 3.2.2 — validar
     compatibilidade), ou aplicar workaround/fix no chart/DB.
   - Atualizar `docs/versions.md`, README e AGENTS se a versão mudar.
2. **Quality gate:** no teste atual, `dbt build` falha com duplicata (esperado), mas
   `dbt test --select unique_fct_orders` retorna 0. Inspecionar a saída do `dbt build`
   para confirmar se a tabela `fct_orders` chega a ser materializada antes da falha;
   ajustar o fluxo (ex.: `dbt run` antes do `dbt test` ou usar `dbt build` como gate).
3. **Testes de fluxo/backfill:** após estabilizar o scheduler, rodar `make test` do zero
   (`make down`, `make up`, `make test`) e validar os 4 testes (registro, trigger,
   backfill e quality gate).
4. **Documentação:** atualizar README/AGENTS/SPEC/`docs/runbook.md` do Lab 04 com o
   comportamento final (catchup desligado, backfill explícito, cleanup) e atualizar
   `docs/handoff.md`/`docs/roadmap.md` quando o Lab 04 estiver verde.
5. **Commit/push** das alterações do Lab 04 somente após `make test` passar.

## Próximos passos gerais (após Lab 04)

- Reexecutar Lab 01 também no caminho minikube (`make up-minikube` / `make down-minikube`)
  para confirmar que a correção do namespace do Lab 03 não afetou nada.
- Rodar gitleaks e (se disponível) scanner de imagens nos labs antes do commit final.
- Conferir CI/Lint/Security do `dataops` e de cada lab após os pushes.
- Revisar a documentação de estado (`docs/handoff.md`) para refletir a rodada de 2026-12-17.
