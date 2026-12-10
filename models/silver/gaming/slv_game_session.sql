{{ config(**delta_managed(incremental=true, unique_key='session_id', tags=['silver', 'gaming'])) }}

with source as (

    select * from {{ ref('game_session') }}

),

cleaned as (

    select
        session_id,
        store_id,
        machine_id,
        player_id,
        cast(started_at as timestamp) as started_at,
        cast(ended_at as timestamp) as ended_at,
        cast(credits_in as int) as credits_in,
        cast(credits_out as int) as credits_out,
        cast(updated_at as timestamp) as updated_at,
        cast(
            (unix_timestamp(ended_at) - unix_timestamp(started_at)) / 60.0
            as decimal(18, 2)
        ) as session_minutes
    from source
    where session_id is not null

)

select * from cleaned
where 1 = 1
{{ watermark_filter('updated_at') }}