{{ config(**delta_managed(
    incremental=true,
    unique_key='session_id',
    zorder=['store_id', 'business_date'],
    tags=['gold', 'fact', 'gaming', 'delta_maintenance'],
)) }}

select
    session_id,
    store_id,
    machine_id,
    player_id,
    cast(started_at as date) as business_date,
    credits_in,
    credits_out,
    credits_in - credits_out as credits_spent,
    session_minutes,
    updated_at
from {{ ref('slv_game_session') }}
where 1 = 1
{{ watermark_filter('updated_at') }}