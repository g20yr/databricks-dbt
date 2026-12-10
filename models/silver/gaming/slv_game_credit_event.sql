{{ config(**delta_managed(incremental=true, unique_key='event_id', tags=['silver', 'gaming'])) }}

with source as (

    select * from {{ ref('game_credit_event') }}

),

cleaned as (

    select
        event_id,
        session_id,
        lower(trim(event_type)) as event_type,
        cast(credits as int) as credits,
        cast(event_at as timestamp) as event_at,
        cast(updated_at as timestamp) as updated_at
    from source
    where event_id is not null

)

select * from cleaned
where 1 = 1
{{ watermark_filter('updated_at') }}