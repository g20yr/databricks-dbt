{{ config(**delta_managed(
    incremental=true,
    unique_key=['store_id', 'business_date'],
    zorder=['store_id', 'business_date'],
    tags=['gold', 'aggregate', 'delta_maintenance'],
)) }}

with pos as (

    select
        store_id,
        business_date,
        sum(net_sales) as pos_sales
    from {{ ref('fct_pos_sales') }}
    group by 1, 2

),

gaming as (

    select
        store_id,
        business_date,
        sum(credits_spent) as game_credits_spent,
        sum(session_minutes) as game_minutes
    from {{ ref('fct_game_play') }}
    group by 1, 2

),

labor as (

    select
        store_id,
        business_date,
        sum(actual_hours) as labor_hours,
        sum(labor_cost) as labor_cost
    from {{ ref('fct_labor_hours') }}
    group by 1, 2

),

spine as (

    select store_id, business_date from pos
    union distinct
    select store_id, business_date from gaming
    union distinct
    select store_id, business_date from labor

),

final as (

    select
        spine.store_id,
        spine.business_date,
        coalesce(pos.pos_sales, 0) as pos_sales,
        coalesce(gaming.game_credits_spent, 0) as game_credits_spent,
        coalesce(gaming.game_minutes, 0) as game_minutes,
        coalesce(labor.labor_hours, 0) as labor_hours,
        coalesce(labor.labor_cost, 0) as labor_cost,
        case
            when coalesce(pos.pos_sales, 0) = 0 then null
            else round(coalesce(labor.labor_cost, 0) / pos.pos_sales, 4)
        end as labor_cost_pct_of_sales
    from spine
    left join pos
        on spine.store_id = pos.store_id and spine.business_date = pos.business_date
    left join gaming
        on spine.store_id = gaming.store_id and spine.business_date = gaming.business_date
    left join labor
        on spine.store_id = labor.store_id and spine.business_date = labor.business_date

)

select * from final