# dbt checks (v2)

Place [dbt checks](https://docs.getdbt.com/) SQL files here. They run with `dbt check` and on `dbt build` unless skipped.

Example standards to add:

- Gold facts must expose `updated_at`
- Models tagged `gold` require descriptions in YAML

CI runs `dbt check` when checks are defined (currently non-blocking if empty).