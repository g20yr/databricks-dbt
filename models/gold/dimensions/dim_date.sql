{{ config(**delta_managed(tags=['gold', 'dimension'])) }}

select
    cast(date_day as date) as date_day,
    cast(is_weekend as boolean) as is_weekend,
    cast(fiscal_year as int) as fiscal_year,
    cast(fiscal_quarter as int) as fiscal_quarter
from {{ source('raw_shared', 'calendar') }}