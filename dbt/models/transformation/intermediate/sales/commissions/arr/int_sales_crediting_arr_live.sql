-- int_sales_crediting_arr_live.sql
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['hourly']
) }}


with credits as (
    select
        * exclude (crediting_date),
        crediting_date::timestamp_tz as t_crediting_date --this is needed as the daily snapshot cannot have a data type change
    from {{ ref('int_sales_crediting_arr_union') }}
),

account_attribution as (
    select *
    from {{ ref('int_salesforce_accounts_daily') }}
),

latest_attribution_date as (
    select max(partition_date) as max_attribution_date
    from account_attribution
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

credits_validation as (
    select
        cr.*,
        iff(syf.primary_product_code is not null, true, false) as is_valid_deal
    from credits as cr
        left join spec_year_filter as syf
            on
                cr.organization_id = syf.organization_id
                and (case
                    when cr.contract_category = 'gp' then 'gp'
                    when cr.crediting_value_rule = 'engage' then 'eng'
                end) = syf.primary_product_code
),

-- This stacks all Core cases with the filtered Spec cases
credits_core_sc as (
    select
        'CORE' as crediting_owner_type,
        null as crediting_owner_subtype,
        uid,
        * exclude (uid),
        null as core_credit_id
    from credits_validation    
    -- Core AEs are skipped in HRIS SPIFF
    where
        crediting_value_rule != 'hris'

    union all

    select
        'SPECIALIST' as crediting_owner_type,
        'GP' as crediting_owner_subtype,
        {{ dbt_utils.generate_surrogate_key(['uid', 'crediting_owner_type', 'crediting_owner_subtype']) }} as uid,
        * exclude (uid),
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
        * exclude (uid),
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
        * exclude (uid),
        uid as core_credit_id
    from credits_validation
    where
        crediting_value_rule = 'hris'
        and t_crediting_date >= '2025-08-01' -- Policy only started on August 2025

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
        c.core_credit_id,
        case
            when c.crediting_owner_type = 'CORE' then a.account_owner_id
            when c.crediting_owner_type = 'SPECIALIST' and c.crediting_owner_subtype = 'GP' then a.global_payroll_solutions_consultant_id
            when c.crediting_owner_type = 'SPECIALIST' and c.crediting_owner_subtype in ('ENGAGE', 'HRIS') then a.hris_solutions_consultant_id
        end as crediting_owner_user_id,

        -- credit info
        c.contract_category,
        c.crediting_value_rule,
        c.revenue_stream_id,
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

        left join {{ ref('int_organization_sales_crediting_windows') }} as cw
            on c.organization_id = cw.organization_id

        left join latest_attribution_date as la
            on true

        left join account_attribution as a
            on
                c.organization_id = a.organization_id
                and current_date_crediting_date = a.partition_date
)

select * from final
