-- int_organization_product_usage_daily.sql

{{
  config(
    materialized = 'table',
    snowflake_warehouse = 'TRANSFORMING_S',
    schema = 'core',
    tags = ['daily', 'core', 'product_usage']
  )
}}

with daily_organization_spine as ( -- import date / organization_id values for date spine
    select
        reporting_date,
        organization_id
    from {{ ref('int_organization_spine_daily') }}
    where organization_id != 'no_organization_attributed'
    group by all
),

contracts_active as ( -- Retrieve active contracts by type by day by org
    select
        ac.date,
        ac.organization_id::string as organization_id,
        count_if(ac.is_active = true) as total_contracts_active,
        count_if(ac.contract_type_main = 'gp' and ac.is_active = true) as gp_contracts_active,
        count_if(ac.contract_type_main = 'eor' and ac.is_active = true) as eor_contracts_active,
        count_if(ac.contract_type_main = 'ic' and ac.is_active = true) as ic_contracts_active,
        count_if(ac.contract_type_main = 'ic' and ac.is_shielded and ac.is_active = true) as ic_shielded_contracts_active,
        count_if(ac.contract_type_main = 'peo' and ac.is_active = true) as peo_contracts_active,
        count_if(ac.contract_type_main = 'hris' and ac.is_active = true) as hris_contracts_active,
        count_if(ac.contract_type_main = 'cmod' and ac.is_active = true) as cmod_contracts_active
    from {{ ref('int_all_contracts_activity') }} as ac
    group by all
),

eor__eor_contracts_cte1 as ( -- final calculation for EOR Contracts product metrics
    select
        date,
        organization_id,
        'contract' as feature_category,
        'eor_contracts' as feature_name,
        'eor_contracts_active' as input_metric_1_name,
        'total_contracts_active' as input_metric_2_name,
        'pct_active_eor_contracts' as output_metric_name,
        eor_contracts_active as input_metric_1,
        total_contracts_active as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric > 0 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted

    from contracts_active
    where total_contracts_active > 0
),

gp__gp_contracts_cte1 as ( -- final calculation for GP Contracts product metrics
    select
        date,
        organization_id,
        'contract' as feature_category,
        'gp_contracts' as feature_name,
        'gp_contracts_active' as input_metric_1_name,
        'total_contracts_active' as input_metric_2_name,
        'pct_active_gp_contracts' as output_metric_name,
        gp_contracts_active as input_metric_1,
        total_contracts_active as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric > 0 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted

    from contracts_active
    where total_contracts_active > 0
),

ic__ic_contracts_cte1 as ( -- final calculation for IC Contracts product metrics
    select
        date,
        organization_id,
        'contract' as feature_category,
        'ic_contracts' as feature_name,
        'ic_contracts_active' as input_metric_1_name,
        'total_contracts_active' as input_metric_2_name,
        'pct_active_ic_contracts' as output_metric_name,
        ic_contracts_active as input_metric_1,
        total_contracts_active as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric > 0 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted

    from contracts_active
    where total_contracts_active > 0
),

peo__peo_contracts_cte1 as ( -- final calculation for PEO Contracts product metrics
    select distinct
        ca.date,
        ca.organization_id,
        'contract' as feature_category,
        'peo_contracts' as feature_name,
        'peo_contracts_active' as input_metric_1_name,
        'total_contracts_active' as input_metric_2_name,
        'pct_active_peo_contracts' as output_metric_name,
        ca.peo_contracts_active as input_metric_1,
        ca.total_contracts_active as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric > 0 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted

    from contracts_active as ca
        left join {{ ref('stg_deel_public__legal_entities') }} as le
            on ca.organization_id = le.organization_id
    where
        ca.total_contracts_active > 0
        and le.country_code = 'US'
),

hris__hris_contracts_cte1 as ( -- final calculation for HRIS Contracts product metrics
    select
        date,
        organization_id,
        'contract' as feature_category,
        'hris_contracts' as feature_name,
        'hris_contracts_active' as input_metric_1_name,
        'total_contracts_active' as input_metric_2_name,
        'pct_active_hris_contracts' as output_metric_name,
        hris_contracts_active as input_metric_1,
        total_contracts_active as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric > 0 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted

    from contracts_active
    where total_contracts_active > 0
),

cmod__cmod_contracts_cte1 as ( -- final calculation for CMOD Contracts product metrics
    select
        date,
        organization_id,
        'contract' as feature_category,
        'cmod_contracts' as feature_name,
        'cmod_contracts_active' as input_metric_1_name,
        'total_contracts_active' as input_metric_2_name,
        'pct_active_cmod_contracts' as output_metric_name,
        cmod_contracts_active as input_metric_1,
        total_contracts_active as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric > 0 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted

    from contracts_active
    where total_contracts_active > 0
),

eor__eor_expenses_cte_1 as ( -- initial aggregation for EOR Expense Feature metrics
    select
        ca.date,
        ca.organization_id,
        'eor' as feature_category,
        'eor_expenses' as feature_name,
        count(distinct case
            when
                b_icfd.feature_name = 'eor_expenses'
                and b_icfd.first_usage_date <= ca.date
                and (b_icfd.last_usage_date >= dateadd(day, -89, ca.date) or b_icfd.last_usage_date is null)
                then b_icfd.contract_id
        end) as eor_contracts_w_expenses_90r,
        max(ca.eor_contracts_active) as eor_contracts_active
    from
        contracts_active as ca
        left join {{ ref('int_contract_features_daily') }} as a_icfd
            on
                ca.date = a_icfd.date
                and ca.organization_id = a_icfd.organization_id
        left join --noqa
            (--noqa
                select
                    organization_id,
                    contract_id,
                    feature_name,
                    min(date) as first_usage_date,
                    max(date) as last_usage_date
                from {{ ref('int_contract_features_daily') }}
                where feature_name = 'eor_expenses'
                group by 1, 2, 3
            ) as b_icfd
            on
                ca.organization_id = b_icfd.organization_id
                and ca.date >= b_icfd.first_usage_date
    where ca.eor_contracts_active > 0
    group by 1, 2, 3, 4
),

eor__eor_expenses_cte_2 as ( -- final calculation for EOR Expense Feature metrics
    select
        date,
        organization_id,
        feature_category,
        feature_name,
        'eor_contracts_w_expenses_last_90_days' as input_metric_1_name,
        'eor_contracts_active' as input_metric_2_name,
        'pct_active_eor_contracts_w_expenses' as output_metric_name,
        eor_contracts_w_expenses_90r as input_metric_1,
        eor_contracts_active as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric != 0 and output_metric < .30 then 'early_adoption'
            when output_metric >= .30 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted

    from eor__eor_expenses_cte_1
),


eor__eor_benefits_cte1 as ( -- initial aggregation for EOR Benefits Feature metrics
    select
        ca.date,
        ca.organization_id::string as organization_id,
        'eor' as feature_category,
        'eor_benefits' as feature_name,
        count(distinct case when icfd.feature_name = 'eor_benefits' then icfd.contract_id end) as count_eor_contracts_w_benefits,
        max(ca.eor_contracts_active) as eor_contracts_active
    from contracts_active as ca
        left join {{ ref('int_contract_features_daily') }} as icfd
            on
                ca.date = icfd.date
                and ca.organization_id = icfd.organization_id
                and icfd.feature_name = 'eor_benefits'
    where ca.eor_contracts_active > 0
    group by 1, 2, 3, 4
),

eor__eor_benefits_cte2 as ( -- final calculation for EOR Benefits Feature metrics
    select
        date,
        organization_id,
        feature_category,
        feature_name,
        'eor_contracts_w_benefits' as input_metric_1_name,
        'eor_contracts_active' as input_metric_2_name,
        'pct_active_eor_contracts_w_benefits' as output_metric_name,
        count_eor_contracts_w_benefits as input_metric_1,
        eor_contracts_active as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric != 0 and output_metric < .30 then 'early_adoption'
            when output_metric >= .30 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted

    from eor__eor_benefits_cte1
),

fintech__client_payment_autopay_cte1 as ( -- initial aggregation for Fintech Client Payment AutoPay Feature metrics
    select
        ca.date,
        ca.organization_id::string as organization_id,
        'fintech' as feature_category,
        'client_payment_autopay' as feature_name,
        count_if(icfd.feature_name = 'client_payment_autopay') as contracts_active_w_autopay_enabled,
        ca.eor_contracts_active + ca.ic_contracts_active as ic_eor_contracts_active
    from contracts_active as ca
        left join {{ ref('int_contract_features_daily') }} as icfd
            on
                ca.date = icfd.date
                and ca.organization_id = icfd.organization_id
                and icfd.feature_name = 'client_payment_autopay'
    where
        ca.eor_contracts_active > 0
        or ca.ic_contracts_active > 0
    group by all
),

fintech__client_payment_autopay_cte2 as ( -- final calculation for Fintech Client Payment AutoPay Feature metrics
    select
        date,
        organization_id,
        feature_category,
        feature_name,
        'contracts_active_w_autopay_enabled' as input_metric_1_name,
        'contracts_active' as input_metric_2_name,
        'pct_contracts_active_w_autopay_enabled' as output_metric_name,
        contracts_active_w_autopay_enabled as input_metric_1,
        ic_eor_contracts_active as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric != 0 and output_metric < .30 then 'early_adoption'
            when output_metric >= .30 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted

    from fintech__client_payment_autopay_cte1
),

fintech__deel_billing_credits__cte1 as (
    select
        ca.date,
        ca.organization_id::string as organization_id,
        'fintech' as feature_category,
        'client_payment_billing_credits' as feature_name,
        'orgs_paid_via_billing_credits' as input_metric_1_name,
        'orgs_active' as input_metric_2_name,
        'pct_orgs_paid_via_billing_credits' as output_metric_name_1,
        iff(iofd.metric_result > 0, 1, 0) as input_metric_1,
        1::integer as input_metric_2,
        input_metric_1 / input_metric_2 as output_metric,
        case
            when input_metric_1 = 1 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from contracts_active as ca
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                ca.organization_id = iofd.organization_id
                and iofd.feature_name = 'client_payment_billing_credits'
    where ca.total_contracts_active > 0
    qualify row_number() over (partition by ca.date, ca.organization_id order by iofd.metric_result desc nulls last) = 1
),

fintech__client_payment_prefunding__cte1 as (
    select
        ca.date,
        ca.organization_id::string as organization_id,
        'fintech' as feature_category,
        'client_payment_prefunding' as feature_name,
        'orgs_w_prefunded_balance' as input_metric_1_name,
        'orgs_active' as input_metric_2_name,
        'pct_orgs_w_prefunded_balance' as output_metric_name_1,
        iff(iofd.metric_result > 0, 1, 0) as input_metric_1,
        1::integer as input_metric_2,
        input_metric_1 / input_metric_2 as output_metric,
        case
            when input_metric_1 = 1 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from contracts_active as ca
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                ca.organization_id = iofd.organization_id
                and iofd.feature_name = 'client_payment_prefunding'
    where ca.total_contracts_active > 0
    qualify row_number() over (partition by ca.date, ca.organization_id order by iofd.metric_result desc nulls last) = 1
),

fintech__client_payment_netx_fee__cte1 as (
    select
        ca.date,
        ca.organization_id::string as organization_id,
        'fintech' as feature_category,
        'client_payment_netx_fee' as feature_name,
        'orgs_w_paid_netx_fee' as input_metric_1_name,
        'orgs_active' as input_metric_2_name,
        'pct_orgs_w_paid_netx_fee' as output_metric_name_1,
        iff(iofd.metric_result > 0, 1, 0) as input_metric_1,
        1::integer as input_metric_2,
        input_metric_1 / input_metric_2 as output_metric,
        case
            when input_metric_1 = 1 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from contracts_active as ca
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                ca.organization_id = iofd.organization_id
                and iofd.feature_name = 'client_payment_netx_fee'
    where ca.total_contracts_active > 0
    qualify row_number() over (partition by ca.date, ca.organization_id order by iofd.metric_result desc nulls last) = 1
),

deel_ai__conversations__cte1 as (
    select
        ca.date,
        ca.organization_id::string as organization_id,
        'ai' as feature_category,
        'deel_ai' as feature_name,
        'count_deel_ai_conversations' as input_metric_1_name,
        'orgs_active' as input_metric_2_name,
        'deel_ai_conversations_last_90_days' as output_metric_name_1,
        iofd.metric_result as input_metric_1,
        1::integer as input_metric_2,
        sum(iofd.metric_result)
            over (partition by ca.organization_id order by ca.date asc rows between 89 preceding and current row)
            as output_metric,
        case
            when output_metric >= 1 and output_metric > 15 then 'early_adoption'
            when output_metric >= 15 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted

    from contracts_active as ca
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                ca.date = iofd.reporting_date
                and ca.organization_id = iofd.organization_id
                and iofd.feature_name = 'deel_ai'
    where ca.total_contracts_active > 0
    qualify row_number() over (partition by ca.date, ca.organization_id order by iofd.metric_result desc nulls last) = 1
),

integrations__integration_categories__count_active_orgs__cte1 as (
    select
        ca.date,
        ca.organization_id::string as organization_id,
        'integrations' as feature_category,
        integration_features.feature_name,
        integration_features.metric_name as input_metric_1_name,
        'orgs_active' as input_metric_2_name,
        'pct_orgs' || '_using_' || integration_features.feature_name as output_metric_name,
        coalesce(integrations.metric_result, 0) as input_metric_1,
        1::integer as input_metric_2,
        input_metric_1 / input_metric_2 as output_metric,
        case
            when integrations.metric_result is not null then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(integrations.metric_result is not null, false) as is_adopted
    from contracts_active as ca
        cross join (
            select distinct
                feature_name,
                metric_name
            from {{ ref('int_organization_features_daily') }}
            where feature_category = 'integrations'
        ) as integration_features
        left join {{ ref('int_organization_features_daily') }} as integrations
            on
                ca.date = integrations.reporting_date
                and ca.organization_id = integrations.organization_id
                and integration_features.feature_name = integrations.feature_name
    where ca.total_contracts_active > 0
),

contracts__contracts_provided_equipment_cte1 as (
    select
        ca.date,
        ca.organization_id::string as organization_id,
        'contracts' as feature_category,
        'contracts_provided_equipment' as feature_name,
        count(distinct case when icfd.feature_name = 'contracts_provided_equipment' then icfd.contract_id end)
            as count_contracts_w_provided_equipment,
        max(ca.total_contracts_active) as total_contracts_active
    from contracts_active as ca
        left join {{ ref('int_contract_features_daily') }} as icfd
            on
                ca.date = icfd.date
                and ca.organization_id = icfd.organization_id
                and icfd.feature_name = 'contracts_provided_equipment'
    where ca.total_contracts_active > 0
    group by 1, 2, 3, 4
),

contracts__contracts_provided_equipment_cte2 as (
    select
        date,
        organization_id,
        feature_category,
        feature_name,
        'active_contracts_with_provided_equipment' as input_metric_1_name,
        'total_active_contracts' as input_metric_2_name,
        'pct_active_contracts_with_provided_equipment' as output_metric_name,
        count_contracts_w_provided_equipment as input_metric_1,
        total_contracts_active as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric != 0 and output_metric < .10 then 'early_adoption'
            when output_metric >= .10 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted

    from contracts__contracts_provided_equipment_cte1
),

contracts__contracts_hofy_equipment_cte1 as (
    select
        ca.date,
        ca.organization_id::string as organization_id,
        'contracts' as feature_category,
        'contracts_hofy_equipment' as feature_name,
        count(distinct case when icfd.feature_name = 'contracts_hofy_equipment' then icfd.contract_id end) as count_contracts_w_hofy_equipment,
        max(ca.total_contracts_active) as total_contracts_active
    from contracts_active as ca
        left join {{ ref('int_contract_features_daily') }} as icfd
            on
                ca.date = icfd.date
                and ca.organization_id = icfd.organization_id
                and icfd.feature_name = 'contracts_hofy_equipment'
    where ca.total_contracts_active > 0
    group by 1, 2, 3, 4
),

contracts__contracts_hofy_equipment_cte2 as (
    select
        date,
        organization_id,
        feature_category,
        feature_name,
        'active_contracts_with_hofy_equipment' as input_metric_1_name,
        'total_active_contracts' as input_metric_2_name,
        'pct_active_contracts_with_hofy_equipment' as output_metric_name,
        count_contracts_w_hofy_equipment as input_metric_1,
        total_contracts_active as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric != 0 and output_metric < .10 then 'early_adoption'
            when output_metric >= .10 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted

    from contracts__contracts_hofy_equipment_cte1
),

contracts__contracts_travel_insurance_cte1 as (
    select
        ca.date,
        ca.organization_id::string as organization_id,
        'contracts' as feature_category,
        'contracts_travel_insurance' as feature_name,
        count(distinct case when icfd.feature_name = 'contracts_travel_insurance' then icfd.contract_id end) as count_contracts_w_travel_insuarnce,
        max(ca.ic_shielded_contracts_active) as ic_shielded_contracts_active,
        max(ca.eor_contracts_active) as eor_contracts_active
    from contracts_active as ca
        left join {{ ref('int_contract_features_daily') }} as icfd
            on
                ca.date = icfd.date
                and ca.organization_id = icfd.organization_id
                and icfd.feature_name = 'contracts_travel_insurance'
    where
        ca.ic_shielded_contracts_active > 0
        or ca.eor_contracts_active > 0
    group by 1, 2, 3, 4
),

contracts__contracts_travel_insurance_cte2 as (
    select
        date,
        organization_id,
        feature_category,
        feature_name,
        'active_contracts_with_travel_insurance' as input_metric_1_name,
        'active_eor_contracts + active_ic_shielded_contracts' as input_metric_2_name,
        'pct_active_contracts_with_travel_insurance' as output_metric_name,
        count_contracts_w_travel_insuarnce as input_metric_1,
        ic_shielded_contracts_active + eor_contracts_active as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric != 0 and output_metric < .05 then 'early_adoption'
            when output_metric >= .05 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted

    from contracts__contracts_travel_insurance_cte1
),

contracts__contracts_equity_cte1 as (
    select
        ca.date,
        ca.organization_id::string as organization_id,
        'contracts' as feature_category,
        'contracts_equity' as feature_name,
        count(distinct case when icfd.feature_name = 'contracts_equity' then icfd.contract_id end) as count_contracts_w_equity,
        max(ca.total_contracts_active) as total_contracts_active
    from contracts_active as ca
        left join {{ ref('int_contract_features_daily') }} as icfd
            on
                ca.date = icfd.date
                and ca.organization_id = icfd.organization_id
                and icfd.feature_name = 'contracts_equity'
    where
        ca.total_contracts_active > 0
        and ca.ic_shielded_contracts_active = 0
    group by 1, 2, 3, 4
),

contracts__contracts_equity_cte2 as (
    select
        date,
        organization_id,
        feature_category,
        feature_name,
        'active_contracts_with_equity' as input_metric_1_name,
        'total_active_contracts' as input_metric_2_name,
        'pct_active_contracts_with_equity' as output_metric_name,
        count_contracts_w_equity as input_metric_1,
        total_contracts_active as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric != 0 and output_metric < .05 then 'early_adoption'
            when output_metric >= .05 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted

    from contracts__contracts_equity_cte1
),

feature_metric_union as (
    select *
    from eor__eor_contracts_cte1

    union all

    select *
    from gp__gp_contracts_cte1

    union all

    select *
    from ic__ic_contracts_cte1

    union all

    select *
    from peo__peo_contracts_cte1

    union all

    select *
    from hris__hris_contracts_cte1

    union all

    select *
    from cmod__cmod_contracts_cte1

    union all

    select *
    from eor__eor_expenses_cte_2

    union all

    select *
    from eor__eor_benefits_cte2

    union all

    select *
    from deel_ai__conversations__cte1

    union all

    select *
    from fintech__client_payment_autopay_cte2

    union all

    select *
    from fintech__deel_billing_credits__cte1

    union all

    select *
    from fintech__client_payment_prefunding__cte1

    union all

    select *
    from fintech__client_payment_netx_fee__cte1

    union all
    select *
    from integrations__integration_categories__count_active_orgs__cte1

    union all
    select *
    from contracts__contracts_provided_equipment_cte2

    union all
    select *
    from contracts__contracts_hofy_equipment_cte2

    union all
    select *
    from contracts__contracts_travel_insurance_cte2

    union all
    select *
    from contracts__contracts_equity_cte2
),

final as ( -- Join daily_contract_spine to the contract features union cte
    select
        {{ dbt_utils.generate_surrogate_key(
            ['spine.reporting_date', 'spine.organization_id', 'metrics.feature_category', 'metrics.feature_name']
        ) }} as unique_key,

        spine.reporting_date,
        spine.organization_id,

        metrics.feature_category,
        metrics.feature_name,
        metrics.input_metric_1_name,
        metrics.input_metric_2_name,
        metrics.output_metric_name,
        metrics.input_metric_1,
        metrics.input_metric_2,
        metrics.output_metric,
        metrics.adoption_status,
        metrics.is_adopted

    from daily_organization_spine as spine
        left join feature_metric_union as metrics
            on
                spine.reporting_date::date = metrics.date::date
                and spine.organization_id = metrics.organization_id
)

select *
from final
