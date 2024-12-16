-- rpt_product_pipeline_sales_forecast.sql
{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'machine_learning',
    tags = ['daily'],
    persist_docs={"relation": true, "columns": true}
) }}

with dim_organization as (
    select
        account_id,
        organization_id,
        company_segment
    from
        {{ ref('dim_organization') }}
    where
        account_id is not null
),

median_pricing as (
    -- Get median pricing for salesforce line item product name
    select
        soli.product_name,
        soli.line_item_country_name as country_name,
        dc.alpha_2 as country_code,
        median(soli.net_price) as median_net_price
    from
        {{ ref('salesforce_opportunity_line_items') }} as soli
        left join {{ ref('salesforce_opportunities') }} as so
            on soli.opportunity_id = so.opportunity_id
        left join {{ ref('dim_country') }} as dc
            on soli.line_item_country_name = dc.alpha_2
    where
        (
            soli.order_form_year is null
            or soli.order_form_year = 'Year 1'
        )
        and so.opportunity_close_date >= dateadd('month', -3, date_trunc('month', current_date()))
        and so.opportunity_close_date < dateadd('month', 1, date_trunc('month', current_date()))
        and so.stage_name = 'Closed Won'
    group by all
),

salesforce_opportunity_line_items as (
    -- Salesforce line items for estimating future onboardings
    select
        so.account_id,
        sa.organization_id,
        soli.line_item_country_name as country_name,
        dc.alpha_2 as country_code,
        -- TODO: remove this once new logic is in
        do.company_segment as segment,
        soli.opportunity_id,
        so.opportunity_name,
        soli.product_name,
        so.product_code_list,
        dc.deel_region as line_item_region,
        so.opportunity_type,
        so.stage_name,
        sa.account_owner_id_current as opportunity_owner_id,
        su1.name as opportunity_owner_name,
        so.num_days_since_last_stage_change,
        soli.line_item_created_at,
        so.opportunity_close_date,
        so.first_invoice_date,
        soli.order_form_start_date,
        soli.order_form_year,
        mp.median_net_price,
        sum(
            coalesce(
                soli.line_item_quantity_first_pay_cycle,
                soli.line_item_quantity,
                0
            )
        ) as coalesced_line_item_quantity
    from
        {{ ref('salesforce_opportunity_line_items') }} as soli
        left join median_pricing as mp
            on
                soli.product_name = mp.product_name
                and soli.line_item_country_name = mp.country_name
        left join {{ ref('salesforce_opportunities') }} as so
            on soli.opportunity_id = so.opportunity_id
        left join {{ ref('salesforce_accounts') }} as sa
            on so.account_id = sa.account_id
        left join {{ ref('salesforce_users') }} as su1
            on sa.account_owner_id_current = su1.user_id
        left join {{ ref('salesforce_users') }} as su2
            on so.opportunity_owner_id = su2.user_id
        left join {{ ref('dim_country') }} as dc
            on soli.line_item_country_name = dc.name
        left join dim_organization as do
            on so.account_id = do.account_id
    group by all
),

final as (
    -- Estimating onboarding start dates from Salesforce line items
    select
        -- Basic client information
        soli.account_id,
        soli.organization_id,
        soli.country_name,
        soli.country_code,
        soli.segment,

        -- Salesforce line items
        soli.opportunity_id,
        soli.opportunity_name,
        soli.opportunity_owner_id,
        soli.opportunity_owner_name,
        soli.product_name,
        soli.product_code_list,
        soli.line_item_region,
        soli.opportunity_type,
        soli.stage_name,
        soli.num_days_since_last_stage_change,
        soli.line_item_created_at,
        soli.opportunity_close_date,
        soli.first_invoice_date,
        soli.order_form_start_date,
        soli.order_form_year,
        soli.coalesced_line_item_quantity,
        soli.median_net_price,

        -- Onboarding timing estimation
        case
            when soli.stage_name in (
                'Pre-Qualification',
                'Sales Qualified',
                'Evaluation'
            ) then 'Early Sales Pipeline'
            when soli.stage_name in ('Proposal \\ Negotiation', 'Mutual Agreement') then 'Late Sales Pipeline'
            when soli.stage_name in ('Onboarding', 'Closed Won') then 'Signed'
        end as pipeline_class,
        case
            when soli.segment = 'ENT'
                then (
                    case
                        when soli.stage_name = 'Pre-Qualification' then 210
                        when soli.stage_name = 'Sales Qualified' then 180
                        when soli.stage_name = 'Evaluation' then 150
                        when soli.stage_name = 'Proposal \\ Negotiation' then 120
                        when soli.stage_name = 'Mutial Agreement' then 60
                        when soli.stage_name = 'Onboarding' then 0
                        when soli.stage_name = 'Closed Won' then 0
                    end
                )
            else (
                case
                    when soli.stage_name = 'Pre-Qualification' then 175
                    when soli.stage_name = 'Sales Qualified' then 150
                    when soli.stage_name = 'Evaluation' then 125
                    when soli.stage_name = 'Proposal \\ Negotiation' then 100
                    when soli.stage_name = 'Mutial Agreement' then 40
                    when soli.stage_name = 'Onboarding' then 0
                    when soli.stage_name = 'Closed Won' then 0
                end
            )
        end as num_days_estimated_to_onboarding,
        case
            when soli.segment = 'ENT'
                then (
                    case
                        when soli.stage_name = 'Pre-Qualification' then 30
                        when soli.stage_name = 'Sales Qualified' then 30
                        when soli.stage_name = 'Evaluation' then 30
                        when soli.stage_name = 'Proposal \\ Negotiation' then 60
                        when soli.stage_name = 'Mutial Agreement' then 60
                        when soli.stage_name = 'Onboarding' then 60
                        when soli.stage_name = 'Closed Won' then 0
                    end
                )
            else (
                case
                    when soli.stage_name = 'Pre-Qualification' then 25
                    when soli.stage_name = 'Sales Qualified' then 25
                    when soli.stage_name = 'Evaluation' then 25
                    when soli.stage_name = 'Proposal \\ Negotiation' then 50
                    when soli.stage_name = 'Mutial Agreement' then 50
                    when soli.stage_name = 'Onboarding' then 60
                    when soli.stage_name = 'Closed Won' then 0
                end
            )
        end as num_days_estimated_in_stage,
        case
            when soli.stage_name in ('Closed Won', 'Onboarding') then false
            when soli.num_days_since_last_stage_change > num_days_estimated_in_stage * 2 then true
            else false
        end as is_stale_opportunity,
        coalesce(soli.order_form_start_date, soli.opportunity_close_date) as naive_start_date,
        case
            when soli.opportunity_type = 'New Business'
                then dateadd(
                    'day',
                    60 + num_days_estimated_to_onboarding - soli.num_days_since_last_stage_change,
                    current_date()
                )
            else dateadd(
                'day',
                30 + num_days_estimated_to_onboarding - soli.num_days_since_last_stage_change,
                current_date()
            )
        end as estimated_start_date,
        case
            when
                estimated_start_date is not null
                and naive_start_date < estimated_start_date then estimated_start_date
            else naive_start_date
        end as later_naive_or_estimated_start_date,
        coalesce(
            datediff('day', current_date(), later_naive_or_estimated_start_date) > 0
            and datediff('day', current_date(), later_naive_or_estimated_start_date) <= 60
            and soli.stage_name not in ('Closed Won', 'Onboarding'), false
        ) as is_unrealistic_later_start_date,
        case
            when
                pipeline_class = 'Early Sales Pipeline'
                and datediff('month', current_date(), later_naive_or_estimated_start_date) <= 4 then dateadd('day', 120, current_date())
            when
                pipeline_class = 'Late Sales Pipeline'
                and datediff('month', current_date(), later_naive_or_estimated_start_date) <= 3 then dateadd('day', 90, current_date())
            when
                pipeline_class = 'Signed'
                and datediff('month', current_date(), later_naive_or_estimated_start_date) <= 2 then dateadd('day', 60, current_date())
            else later_naive_or_estimated_start_date
        end as adjusted_estimated_start_date,

        -- Onboarding count and mrr estimation
        case
            when soli.stage_name = 'Sales Qualified' then soli.coalesced_line_item_quantity * 0.0371
            when soli.stage_name = 'Evaluation' then soli.coalesced_line_item_quantity * 0.0811
            when soli.stage_name = 'Proposal \\ Negotiation' then soli.coalesced_line_item_quantity * 0.2116
            when soli.stage_name = 'Mutual Agreement' then soli.coalesced_line_item_quantity * 0.61
            when soli.stage_name in ('Onboarding', 'Closed Won') then soli.coalesced_line_item_quantity * 1
        end as adjusted_quantity,
        case
            when soli.opportunity_type = 'New Business'
                then
                    case
                        when soli.stage_name = 'Sales Qualified' then 0.0371
                        when soli.stage_name = 'Evaluation' then 0.0811
                        when soli.stage_name = 'Proposal \\ Negotiation' then 0.2116
                        when soli.stage_name = 'Mutual Agreement' then 0.61
                        when soli.stage_name in ('Onboarding', 'Closed Won') then 1
                    end
            else 0
        end as adjusted_entity_quantity,
        adjusted_quantity * soli.median_net_price as mrr
    from
        salesforce_opportunity_line_items as soli
        -- left join {{ ref('rpt_product_pipeline_stage_analysis') }} as psa
        --     on
        --         '%' + soli.product_code_list + '%' like psa.product_code
        --         and soli.opportunity_type = psa.opportunity_type
)

select *
from
    final
