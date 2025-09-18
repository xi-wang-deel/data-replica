-- int_sales_crediting_arr_live.sql
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['hourly']
) }}


with credits as (
    select
        cau.* exclude (crediting_date),
        cau.crediting_date::timestamp_tz as t_crediting_date, --this is needed as the daily snapshot cannot have a data type change
        coalesce(rs.primary_product_code, 'no_primary_product_attributed') as primary_product_code,
        case
            when cau.revenue_stream_id = '-1' then 'HRIS'
            else rs.new_revenue_stream
        end as revenue_stream_name
    from {{ ref('int_sales_crediting_arr_union') }} as cau
        left join {{ ref('stg_deel_revenue__revenue_streams') }} as rs
            on cau.revenue_stream_id = rs.revenue_stream_id
),

account_attribution as (
    select *
    from {{ ref('int_salesforce_accounts_daily') }}
),

latest_attribution_date as (
    select max(partition_date) as max_attribution_date
    from account_attribution
),

crediting_windows as (
    select *
    from {{ ref('int_organization_sales_crediting_windows') }}
),

-- ==========================
-- Valid Order Forms logic
-- ==========================

-- Get the totals per organization and product
valid_order_forms as (
    select
        order_forms.organization_id,
        order_forms.primary_product_code,
        order_forms.opportunity_id,
        order_forms.won_date,
        opp.opportunity_owner_id,
        cw.account_owner_segment,
        cw.account_owner_sub_segment,
        sum(order_forms.committed_revenue_usd) as total_committed_revenue_usd
    from {{ ref('int_order_form_line_items') }} as order_forms
        left join crediting_windows as cw
            on order_forms.account_id = cw.account_id
        left join {{ ref('int_salesforce_opportunities_daily') }} as opp
            on
                order_forms.opportunity_id = opp.opportunity_id
                and order_forms.won_date::date = opp.partition_date
    -- We consider as valid, all order forms signed before the CW end date
    where
        order_forms.won_date <= cw.crediting_window_end
        and order_forms.won_date is not null
        and order_forms.won_date::date >= '2025-07-01'
        -- Policy valid only for MM and SMB2 segments
        and (
            cw.account_owner_segment = 'MM'
            or
            (cw.account_owner_segment = 'SMB' and cw.account_owner_sub_segment = 'SMB2')
        )
    group by all
),

-- Compute the adjusted_crediting_arr
base as (
    select
        c.*,
        vof.opportunity_owner_id,
        c.crediting_mrr * 12 as crediting_arr,
        vof.total_committed_revenue_usd,
        sum(crediting_arr) over (
            partition by c.organization_id, c.primary_product_code
            order by c.t_crediting_date
            rows between unbounded preceding and 1 preceding
        ) as prior_credits,
        vof.total_committed_revenue_usd
        - coalesce(prior_credits, 0) as remaining_commitment,
        least(
            crediting_arr,
            greatest(vof.total_committed_revenue_usd - coalesce(prior_credits, 0), 0)
        ) as adjusted_crediting_arr
    from credits as c
        inner join valid_order_forms as vof
            on
                c.organization_id = vof.organization_id
                and c.primary_product_code = vof.primary_product_code
                and c.t_crediting_date::date >= vof.won_date
),

base_normalized as (
    select
        base.uid,
        base.organization_id,
        base.contract_id,
        base.contract_category,
        base.revenue_stream_id,
        base.revenue_stream_name,
        base.crediting_value_rule,
        base.adjusted_crediting_arr / 12 as crediting_mrr,
        base.t_crediting_date,
        base.primary_product_code,
        base.opportunity_owner_id
    from base
        left join {{ ref('stg_salesforce_deel__users') }} as users
            on base.opportunity_owner_id = users.user_id
    where
        users.sales_role = 'AE' -- only AEs
        and base.adjusted_crediting_arr > 0 -- only additional credits with value   
),

-- ==========================
-- Core and Spec Attribution
-- ==========================

-- The spec comp should apply to deals signed in 2025 or later
spec_year_filter as (
    select
        bo.organization_id,
        oli.primary_product_code,
        min(opp.order_form_signed_date)::date as first_order_form_signed_date
    from {{ ref('int_salesforce_opportunity_line_items') }} as oli
        left join {{ ref('int_salesforce_opportunities') }} as opp
            on oli.opportunity_id = opp.opportunity_id
        left join {{ ref('base_organization') }} as bo
            on opp.account_id = bo.account_id
    where oli.primary_product_code in ('gp', 'eng') -- This should be revisited when updating or extending the Spec comp
    group by all
    having first_order_form_signed_date >= '2025-01-01'
),

-- HRIS credits are only eligible if there is a Closed Won Opp and an HR Solutions Consultant is assigned
hris_crediting_filter as (
    select distinct bo.organization_id
    from {{ ref('int_salesforce_opportunities') }} as opp
        left join {{ ref('base_organization') }} as bo
            on opp.account_id = bo.account_id
    where
        opp.stage_name in ('Closed Won', 'Onboarding')
        and opp.opportunity_hr_solutions_consultant_id is not null
        and bo.organization_id is not null
),

credits_validation as (
    select
        cr.*,
        case
            when cr.crediting_value_rule != 'hris' and syf.primary_product_code is not null then true
            when cr.crediting_value_rule = 'hris' and hcf.organization_id is not null then true
            else false
        end as is_valid_deal
    from credits as cr
        left join spec_year_filter as syf
            on
                cr.organization_id = syf.organization_id
                and (case
                    when cr.contract_category = 'gp' then 'gp'
                    when cr.crediting_value_rule = 'engage' then 'eng'
                end) = syf.primary_product_code
        left join hris_crediting_filter as hcf
            on cr.organization_id = hcf.organization_id
),

-- This stacks all Core cases with the filtered Spec cases
credits_core_sc as (
    select
        'CORE' as crediting_owner_type,
        null as crediting_owner_subtype,
        uid,
        organization_id,
        contract_id,
        contract_category,
        revenue_stream_id,
        revenue_stream_name,
        crediting_value_rule,
        crediting_mrr,
        t_crediting_date,
        primary_product_code,
        null as opportunity_owner_id,
        null as core_credit_id
    from credits_validation
    -- Core AEs are skipped in HRIS SPIFF
    where
        crediting_value_rule != 'hris'

    union all

    select
        'CORE' as crediting_owner_type,
        'AE' as crediting_owner_subtype,
        {{ dbt_utils.generate_surrogate_key(['uid', 'crediting_owner_type', 'crediting_owner_subtype']) }} as uid,
        organization_id,
        contract_id,
        contract_category,
        revenue_stream_id,
        revenue_stream_name,
        crediting_value_rule,
        crediting_mrr,
        t_crediting_date,
        primary_product_code,
        opportunity_owner_id,
        uid as core_credit_id -- keep the original uid to allow deduplication furhter
    from base_normalized
    -- Core AEs are skipped in HRIS SPIFF
    where
        crediting_value_rule != 'hris'

    union all

    select
        'SPECIALIST' as crediting_owner_type,
        'GP' as crediting_owner_subtype,
        {{ dbt_utils.generate_surrogate_key(['uid', 'crediting_owner_type', 'crediting_owner_subtype']) }} as uid,
        organization_id,
        contract_id,
        contract_category,
        revenue_stream_id,
        revenue_stream_name,
        crediting_value_rule,
        crediting_mrr,
        t_crediting_date,
        primary_product_code,
        null as opportunity_owner_id,
        uid as core_credit_id
    from credits_validation
    where
        contract_category = 'gp'
        and t_crediting_date >= '2025-04-01' -- Policy only started on April 2025
        and is_valid_deal = true

    union all

    select
        'SPECIALIST' as crediting_owner_type,
        'ENGAGE' as crediting_owner_subtype,
        {{ dbt_utils.generate_surrogate_key(['uid', 'crediting_owner_type', 'crediting_owner_subtype']) }} as uid,
        organization_id,
        contract_id,
        contract_category,
        revenue_stream_id,
        revenue_stream_name,
        crediting_value_rule,
        crediting_mrr,
        t_crediting_date,
        primary_product_code,
        null as opportunity_owner_id,
        uid as core_credit_id
    from credits_validation
    where
        crediting_value_rule = 'engage'
        and t_crediting_date >= '2025-04-01' -- Policy only started on April 2025
        and is_valid_deal = true

    union all

    select
        'SPECIALIST' as crediting_owner_type,
        'HRIS' as crediting_owner_subtype,
        {{ dbt_utils.generate_surrogate_key(['uid', 'crediting_owner_type', 'crediting_owner_subtype']) }} as uid,
        organization_id,
        contract_id,
        contract_category,
        revenue_stream_id,
        revenue_stream_name,
        crediting_value_rule,
        crediting_mrr,
        t_crediting_date,
        primary_product_code,
        null as opportunity_owner_id,
        uid as core_credit_id
    from credits_validation
    where
        crediting_value_rule = 'hris'
        and t_crediting_date >= '2025-08-01' -- Policy only started on August 2025
        and is_valid_deal = true

),

-- ======================================
-- DATA ENRICHMENT AND FINAL CALCULATIONS
-- ======================================
-- Adds account and crediting window details to calculate final values
final as (
    select
        -- ids
        c.uid,
        c.organization_id,
        a.account_id,
        c.contract_id,
        c.crediting_owner_type,
        c.crediting_owner_subtype,
        c.core_credit_id,
        case
            when c.crediting_owner_type = 'CORE' and c.crediting_owner_subtype = 'AE' then c.opportunity_owner_id
            when c.crediting_owner_type = 'CORE' then a.account_owner_id
            when c.crediting_owner_type = 'SPECIALIST' and c.crediting_owner_subtype = 'GP' then a.global_payroll_solutions_consultant_id
            when c.crediting_owner_type = 'SPECIALIST' and c.crediting_owner_subtype in ('ENGAGE', 'HRIS') then a.hris_solutions_consultant_id
        end as crediting_owner_user_id,

        -- credit info
        c.contract_category,
        c.crediting_value_rule,
        c.revenue_stream_id,
        c.revenue_stream_name,
        c.t_crediting_date as crediting_date,
        date_trunc(month, c.t_crediting_date) as crediting_month,
        c.crediting_mrr,
        c.crediting_mrr * 12 as crediting_arr,

        -- account info
        case
            when c.crediting_owner_type = 'CORE' then cw.crediting_window_start
            when c.crediting_owner_type = 'SPECIALIST' and c.crediting_owner_subtype = 'GP' then cw.gp_crediting_window_start_date
            when c.crediting_owner_type = 'SPECIALIST' and c.crediting_owner_subtype = 'ENGAGE' then cw.eng_crediting_window_start_date
        end as crediting_window_start,
        case
            when c.crediting_owner_type = 'CORE' then cw.crediting_window_end
            when c.crediting_owner_type = 'SPECIALIST' and c.crediting_owner_subtype = 'GP' then cw.gp_crediting_window_end_date
            when c.crediting_owner_type = 'SPECIALIST' and c.crediting_owner_subtype = 'ENGAGE' then cw.eng_crediting_window_end_date
        end as crediting_window_end,

        coalesce((a.ae_territory_designation is null or a.ae_territory_designation = 'Primary Territory'), false) as is_primary_territory,
        (bo.account_id is not null) as is_admin_synced,
        coalesce(bo.account_name, bo.name) as company_name,
        case
            when c.t_crediting_date > la.max_attribution_date then la.max_attribution_date -- Sometimes current and previous day might be missing form the Accts daily model
            else c.t_crediting_date
        end as current_date_crediting_date -- this is needed to make sure we have data for the current day. We need the data at the end of each day but for the current day we take the latest snapshot in daily

    from credits_core_sc as c

        left join {{ ref('base_organization') }} as bo
            on c.organization_id = bo.organization_id

        left join crediting_windows as cw
            on c.organization_id = cw.organization_id

        left join latest_attribution_date as la
            on true

        left join account_attribution as a
            on
                c.organization_id = a.organization_id
                and current_date_crediting_date = a.partition_date

    -- dedup to deal with Core AE duplicates
    qualify row_number() over (
        partition by
            coalesce(c.core_credit_id, c.uid), -- original Core record has core_credit_id, and the additonal stores the original uid as core_credit_id
            c.crediting_owner_type,
            crediting_owner_user_id -- original Core and additional AE credit that have the same crediting_owner_user_id are duplicates that should be removed
        order by
            (c.crediting_owner_subtype is not null),  -- prioritize original Core credit: crediting_owner_subtype null comes first
            c.crediting_owner_subtype
    ) = 1
)

select *
from final
