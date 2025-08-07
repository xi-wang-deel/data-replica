-- rpt_product_pipeline_stage_analysis.sql
{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'machine_learning',
    tags = ['weekly'],
    persist_docs={"relation": true, "columns": true}
) }}

with sales_flow as (
    select distinct
        split_part(stage_name_ordered, ' ', 1)::int as stage_index,
        stage_name
    from
        {{ ref('int_salesforce_opportunities') }}
    where
        stage_name_ordered is not null
        and stage_name not in ('Proposal\/Negotiation', 'Closed Lost')

    union all

    select 8 as stage_index, 'Activation' as stage_name

    union all

    select 9 as stage_index, 'Go Live' as stage_name
),

sales_ops_stages as (
    select
        {{ dbt_utils.generate_surrogate_key(['so.opportunity_id', 'sf.stage_name']) }} as primary_key,
        so.opportunity_id,
        so.account_id,
        so.opportunity_name,
        so.opportunity_owner_region,
        so.opportunity_owner_sub_region,
        so.opportunity_owner_segment,
        so.num_products,
        so.product_code_list,
        so.opportunity_type,
        so.opportunity_close_date,
        sf.*,
        min(isod.partition_date) as reached_stage_date
    from
        {{ ref('int_salesforce_opportunities') }} as so
        cross join sales_flow as sf
        left join {{ ref('int_salesforce_opportunities_daily') }} as isod
            on
                so.opportunity_id = isod.opportunity_id
                and sf.stage_name = isod.stage_name
    where
        so.sales_qualified_date >= dateadd('month', -13, date_trunc('month', current_date()))
        and so.sales_qualified_date <= dateadd('month', -7, date_trunc('month', current_date()))
    group by all
),

onboarding_steps as (
select
    sf_opportunity_id,
    max(actual_go_live_date) as actual_go_live_date,
    max(active_date) as active_date,
from {{ ref('cs_onboarding') }}
where success_plan_type = 'GP'
group by 1
),

sales_ops_stages_go_live as (
    select
        sos.primary_key,
        sos.opportunity_id,
        sos.account_id,
        sos.opportunity_name,
        sos.opportunity_owner_region,
        sos.opportunity_owner_sub_region,
        sos.opportunity_owner_segment,
        sos.num_products,
        sos.product_code_list,
        sos.opportunity_type,
        sos.opportunity_close_date,
        sos.stage_index,
        sos.stage_name,
        case
            when stage_index = 8 then cso.active_date
            when stage_index = 9 then cso.actual_go_live_date
            else sos.reached_stage_date
        end as reached_stage_date
    from sales_ops_stages as sos
    left join onboarding_steps as cso
    on
        sos.opportunity_id = cso.sf_opportunity_id
),

sales_ops_stages_bounds as (
    select
        sos.*,
        -- previous known date ignoring nulls
        last_value(sos.reached_stage_date ignore nulls)
            over (
                partition by sos.opportunity_id
                order by sos.stage_index
                rows between unbounded preceding and current row
            ) as prev_known_date,
        -- index where the previous known date happened
        last_value(
            iff(sos.reached_stage_date is not null, sos.stage_index, null) ignore nulls
        )
            over (
                partition by sos.opportunity_id
                order by sos.stage_index
                rows between unbounded preceding and current row
            ) as prev_stage_index,

        -- next known date ignoring nulls
        first_value(sos.reached_stage_date ignore nulls)
            over (
                partition by sos.opportunity_id
                order by sos.stage_index
                rows between current row and unbounded following
            ) as next_known_date,
        -- index where the next known date happened
        first_value(
            iff(sos.reached_stage_date is not null, sos.stage_index, null) ignore nulls
        )
            over (
                partition by sos.opportunity_id
                order by sos.stage_index
                rows between current row and unbounded following
            ) as next_stage_index
    from
        sales_ops_stages_go_live as sos
),

sales_ops_stages_interp as (
    select
        sosb.*,
        (
            sosb.reached_stage_date is null
            and sosb.next_known_date is not null
            and sosb.prev_known_date is not null
        ) as is_reached_stage_date_interpolated,
        -- interpotate null reached_stage_date
        coalesce(
            sosb.reached_stage_date,
            sosb.prev_known_date
            + datediff('day', sosb.prev_known_date, sosb.next_known_date)
            * (sosb.stage_index - sosb.prev_stage_index)
            / greatest(sosb.next_stage_index - sosb.prev_stage_index, 1)
        ) as reached_stage_date_interp
    from
        sales_ops_stages_bounds as sosb
)

select
    sosi.primary_key,
    sosi.opportunity_id,
    sosi.account_id,
    sosi.opportunity_name,
    sosi.opportunity_owner_region,
    sosi.opportunity_owner_sub_region,
    sosi.opportunity_owner_segment,
    sosi.num_products,
    sosi.product_code_list,
    sosi.opportunity_type,
    sosi.opportunity_close_date,
    sosi.stage_index,
    sosi.stage_name,
    sosi.is_reached_stage_date_interpolated,
    sosi.reached_stage_date_interp as reached_stage_date,
    datediff(
        'day',
        sosi.reached_stage_date_interp,
        lead(sosi.reached_stage_date_interp) over (
            partition by sosi.opportunity_id
            order by sosi.stage_index
        )
    ) as days_to_next_stage,
    datediff(
        'day',
        sosi.reached_stage_date_interp,
        nth_value(sosi.reached_stage_date_interp, 4) from last over (
            partition by sosi.opportunity_id
            order by sosi.stage_index
        )
    ) as days_to_onboarding,
    datediff(
        'day',
        sosi.reached_stage_date_interp,
        nth_value(sosi.reached_stage_date_interp, 3) from last over (
            partition by sosi.opportunity_id
            order by sosi.stage_index
        )
    ) as days_to_closed_won,
    datediff(
        'day',
        sosi.reached_stage_date_interp,
        nth_value(sosi.reached_stage_date_interp, 2) from last over (
            partition by sosi.opportunity_id
            order by sosi.stage_index
        )
    ) as days_to_activation,
     datediff(
        'day',
        sosi.reached_stage_date_interp,
        last_value(sosi.reached_stage_date_interp) over (
            partition by sosi.opportunity_id
            order by sosi.stage_index
        )
    ) as days_to_go_live
from
    sales_ops_stages_interp as sosi
