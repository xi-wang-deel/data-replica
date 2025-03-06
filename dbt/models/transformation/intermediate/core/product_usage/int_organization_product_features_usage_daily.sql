-- int_organization_product_features_usage_daily.sql

{{
  config(
    materialized = 'table',
    snowflake_warehouse = 'TRANSFORMING_S',
    schema = 'core',
    tags = ['core', 'product_data_hub']
  )
}}


with daily_organization_spine as ( -- import date / organization_id values for date spine
    select
        reporting_date,
        organization_id
    from {{ ref('int_organization_spine_daily') }}
    where organization_id != 'no_organization_attributed'
),

contract_counts as ( -- Generic CTE for any daily count of contracts (not necessarily active) fitting certain criteria per org

    select
        org.reporting_date,
        org.organization_id,
        count_if(
            c.contract_type_main = 'eor' and c.created_at::date between org.reporting_date - 90 and org.reporting_date
        )
            as total_eor_contracts_90d,
        count_if(
            et.status = 'COMPLETED'
            and et.documents_step__confirmed_at::date between org.reporting_date - 90 and org.reporting_date
        )
            as total_terminated_eor_contracts_90d
    from daily_organization_spine as org
        left join {{ ref('int_contracts') }} as c
            on org.organization_id = c.organization_id
        left join {{ ref('int_eor_termination_flows') }} as et
            on c.contract_id = et.contract_id
    group by all

),

active_contract_counts as ( -- CTE for daily count of active contracts per org
    select
        ac.reporting_date as date,
        ac.organization_id::string as organization_id,

        -- contracts
        sum(ac.contracts_active_daily) as total_contracts_active,
        sum(iff(ac.primary_product_code in ('gp', 'usp'), ac.contracts_active_daily, 0)) as gp_contracts_active,
        sum(iff(ac.primary_product_code = 'eor', ac.contracts_active_daily, 0)) as eor_contracts_active,
        sum(iff(ac.primary_product_code in ('ic', 'shd'), ac.contracts_active_daily, 0)) as ic_contracts_active,
        sum(iff(ac.primary_product_code = 'shd', ac.contracts_active_daily, 0)) as ic_shielded_contracts_active,
        sum(iff(ac.primary_product_code = 'peo', ac.contracts_active_daily, 0)) as peo_contracts_active,

        -- profiles
        sum(ac.hris_profiles_with_contract_active) as hris_profiles_with_contract_active,
        sum(ac.profiles_with_contract_active) as profiles_with_contract_active,
        sum(iff(ac.primary_product_code = 'ic', ac.hris_profiles_with_contract_active, 0)) as hris_profiles_with_ic_contracts_active,
        sum(iff(ac.primary_product_code = 'eor', ac.hris_profiles_with_contract_active, 0)) as hris_profiles_with_eor_contracts_active

    from {{ ref('int_organization_contracts_daily') }} as ac
    where ac.organization_id::string != 'no_organization_attributed'
    group by all
),

contracts_additional_aggregates as (
    select
        date as date,
        coalesce(organization_id::numeric::text, 'no_organization_attributed') as organization_id,

        count(iff(
            primary_product_code = 'eor' and is_hourly_compensation and is_active_on_date,
            contract_id, null
        ) = true) as eor_hourly_contracts_active,
        count(iff(
            primary_product_code = 'eor' and has_mobility_revenue and is_active_on_date = true,
            contract_id, null
        )) as eor_mobility_contracts_active,
        count(iff(contract_type_main = 'hris' and is_active_on_date = true, contract_id, null)) as hris_contracts_active,
        count(iff(contract_type_main = 'cmod' and is_active_on_date = true, contract_id, null)) as cmod_contracts_active,
        count(iff(primary_product_code = 'ic' and ic_is_eligible_for_advance_on_date = true, worker_profile_id, null))
            as contractors_eligible_for_deel_advance

    from {{ ref('int_contract_activity_daily') }}
    where organization_id::string != 'no_organization_attributed'
    group by 1, 2
),

total_contracts_cte as ( -- final calculation for all contracts product metric
    select
        date,
        organization_id,
        'contract_type' as feature_category,
        'total_contracts' as feature_name,
        'total_contracts_active' as input_metric_1_name,
        null as input_metric_2_name,
        input_metric_1_name as output_metric_name,
        total_contracts_active as input_metric_1,
        null as input_metric_2,
        input_metric_1 as output_metric,
        case
            when output_metric > 0 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from active_contract_counts
),

eor__eor_contracts_cte1 as ( -- final calculation for EOR Contracts product metrics
    select
        date,
        organization_id,
        'contract_type' as feature_category,
        'eor_contracts' as feature_name,
        'eor_contracts_active' as input_metric_1_name,
        'total_contracts_active' as input_metric_2_name,
        'pct_active_eor_contracts' as output_metric_name,
        eor_contracts_active as input_metric_1,
        total_contracts_active as input_metric_2,
        input_metric_1 / nullif(input_metric_2, 0) as output_metric,
        case
            when output_metric > 0 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted

    from active_contract_counts
    where total_contracts_active > 0
),

eor__eor_hourly_contracts_cte1 as ( -- final calculation for EOR Hourly Contracts product metrics
    select
        acc.date,
        acc.organization_id,
        'contract_type' as feature_category,
        'eor_hourly_contracts' as feature_name,
        'eor_hourly_contracts_active' as input_metric_1_name,
        'eor_contracts_active' as input_metric_2_name,
        'pct_active_eor_hourly_contracts' as output_metric_name,
        cag.eor_hourly_contracts_active as input_metric_1,
        acc.eor_contracts_active as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric > 0 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from active_contract_counts as acc
        left join contracts_additional_aggregates as cag on acc.date = cag.date and acc.organization_id = cag.organization_id
    where acc.eor_contracts_active > 0
),

eor__eor_mobility_contracts_cte1 as ( -- final calculation for EOR Contracts with mobility product metrics
    select
        acc.date,
        acc.organization_id,
        'contract_type' as feature_category,
        'eor_mobility_contracts' as feature_name,
        'eor_mobility_contracts_active' as input_metric_1_name,
        'eor_contracts_active' as input_metric_2_name,
        'pct_active_eor_mobility_contracts' as output_metric_name,
        cag.eor_mobility_contracts_active as input_metric_1,
        acc.eor_contracts_active as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric > 0 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted

    from active_contract_counts as acc
        left join contracts_additional_aggregates as cag on acc.date = cag.date and acc.organization_id = cag.organization_id
    where acc.eor_contracts_active > 0
),

gp__gp_contracts_cte1 as ( -- final calculation for GP Contracts product metrics
    select
        date,
        organization_id,
        'contract_type' as feature_category,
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

    from active_contract_counts
    where total_contracts_active > 0
),

ic__ic_contracts_cte1 as ( -- final calculation for IC Contracts product metrics
    select
        date,
        organization_id,
        'contract_type' as feature_category,
        'ic_contracts' as feature_name,
        'ic_contracts_active' as input_metric_1_name,
        'total_contracts_active' as input_metric_2_name,
        'pct_active_ic_contracts' as output_metric_name,
        ic_contracts_active as input_metric_1,
        total_contracts_active as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 4) as output_metric,
        case
            when output_metric > 0 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted

    from active_contract_counts
    where total_contracts_active > 0
),

ic__ic_shielded_contracts_cte1 as ( -- final calculation for IC Shielded Contracts product metrics
    select
        date,
        organization_id,
        'contract_type' as feature_category,
        'ic_shielded_contracts' as feature_name,
        'ic_shielded_contracts_active' as input_metric_1_name,
        'ic_contracts_active' as input_metric_2_name,
        'pct_active_ic_shielded_contracts' as output_metric_name,
        ic_shielded_contracts_active as input_metric_1,
        ic_contracts_active as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric > 0 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted

    from active_contract_counts
    where ic_contracts_active > 0
),

peo__peo_contracts_cte1 as ( -- final calculation for PEO Contracts product metrics
    select distinct
        acc.date,
        acc.organization_id,
        'contract_type' as feature_category,
        'peo_contracts' as feature_name,
        'peo_contracts_active' as input_metric_1_name,
        'total_contracts_active' as input_metric_2_name,
        'pct_active_peo_contracts' as output_metric_name,
        acc.peo_contracts_active as input_metric_1,
        acc.total_contracts_active as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric > 0 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted

    from active_contract_counts as acc
        left join {{ ref('stg_deel_public__legal_entities') }} as le
            on acc.organization_id = le.organization_id
    where
        acc.total_contracts_active > 0
        and le.country_code = 'US'
),

hris__hris_contracts_cte1 as ( -- final calculation for HRIS Contracts product metrics
    select
        acc.date,
        acc.organization_id,
        'contract_type' as feature_category,
        'hris_contracts' as feature_name,
        'hris_contracts_active' as input_metric_1_name,
        'total_contracts_active' as input_metric_2_name,
        'pct_active_hris_contracts' as output_metric_name,
        cag.hris_contracts_active as input_metric_1,
        acc.total_contracts_active as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric > 0 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted

    from active_contract_counts as acc
        left join contracts_additional_aggregates as cag on acc.date = cag.date and acc.organization_id = cag.organization_id
    where acc.total_contracts_active > 0
),

cmod__cmod_contracts_cte1 as ( -- final calculation for CMOD Contracts product metrics
    select
        acc.date,
        acc.organization_id,
        'contract_type' as feature_category,
        'cmod_contracts' as feature_name,
        'cmod_contracts_active' as input_metric_1_name,
        'total_contracts_active' as input_metric_2_name,
        'pct_active_cmod_contracts' as output_metric_name,
        cag.cmod_contracts_active as input_metric_1,
        acc.total_contracts_active as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric > 0 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted

    from active_contract_counts as acc
        left join contracts_additional_aggregates as cag on acc.date = cag.date and acc.organization_id = cag.organization_id
    where acc.total_contracts_active > 0
),

eor__eor_expenses_cte_1 as ( -- initial aggregation for EOR Expense Feature metrics
    select
        acc.date,
        acc.organization_id,
        'eor' as feature_category,
        'eor_expenses' as feature_name,
        count(distinct case
            when
                b_icfd.feature_name = 'eor_expenses'
                and b_icfd.first_usage_date <= acc.date
                and (b_icfd.last_usage_date >= dateadd(day, -89, acc.date) or b_icfd.last_usage_date is null)
                then b_icfd.contract_id
        end) as eor_contracts_w_expenses_90r,
        max(acc.eor_contracts_active) as eor_contracts_active
    from
        active_contract_counts as acc
        left join {{ ref('int_contract_features_daily') }} as a_icfd
            on
                acc.date = a_icfd.date
                and acc.organization_id = a_icfd.organization_id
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
                group by all
            ) as b_icfd --noqa
            on
                acc.organization_id = b_icfd.organization_id
                and acc.date >= b_icfd.first_usage_date
    where acc.eor_contracts_active > 0
    group by all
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
        acc.date,
        acc.organization_id::string as organization_id,
        'eor' as feature_category,
        'eor_benefits' as feature_name,
        count(distinct case when icfd.feature_name = 'eor_benefits' then icfd.contract_id end)
            as count_eor_contracts_w_benefits,
        max(acc.eor_contracts_active) as eor_contracts_active
    from active_contract_counts as acc
        left join {{ ref('int_contract_features_daily') }} as icfd
            on
                acc.date = icfd.date
                and acc.organization_id = icfd.organization_id
                and icfd.feature_name = 'eor_benefits'
    where acc.eor_contracts_active > 0
    group by all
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

eor__eor_benefits_healthcare_cte1 as ( -- initial aggregation for EOR Healthcare Benefit Feature metrics
    select
        acc.date,
        acc.organization_id::string as organization_id,
        'eor' as feature_category,
        'eor_benefits_healthcare' as feature_name,
        count(distinct case when icfd.feature_name = 'eor_benefits_healthcare' then icfd.contract_id end)
            as count_eor_contracts_w_healthcare_benefit,
        max(acc.eor_contracts_active) as eor_contracts_active
    from active_contract_counts as acc
        left join {{ ref('int_contract_features_daily') }} as icfd
            on
                acc.date = icfd.date
                and acc.organization_id = icfd.organization_id
                and icfd.feature_name = 'eor_benefits_healthcare'
    where acc.eor_contracts_active > 0
    group by all
),

eor__eor_benefits_healthcare_cte2 as ( -- final calculation for EOR Healthcare Benefit Feature metrics
    select
        date,
        organization_id,
        feature_category,
        feature_name,
        'eor_contracts_w_healthcare_benefit' as input_metric_1_name,
        'eor_contracts_active' as input_metric_2_name,
        'pct_active_eor_contracts_w_healthcare_benefit' as output_metric_name,
        count_eor_contracts_w_healthcare_benefit as input_metric_1,
        eor_contracts_active as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric != 0 and output_metric < .30 then 'early_adoption'
            when output_metric >= .30 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted

    from eor__eor_benefits_healthcare_cte1
),

eor__eor_benefits_life_insurance_cte1 as ( -- initial aggregation for EOR life insurance Benefit Feature metrics
    select
        acc.date,
        acc.organization_id::string as organization_id,
        'eor' as feature_category,
        'eor_benefits_life_insurance' as feature_name,
        count(distinct case when icfd.feature_name = 'eor_benefits_life_insurance' then icfd.contract_id end)
            as count_eor_contracts_w_life_insurance_benefit,
        max(acc.eor_contracts_active) as eor_contracts_active
    from active_contract_counts as acc
        left join {{ ref('int_contract_features_daily') }} as icfd
            on
                acc.date = icfd.date
                and acc.organization_id = icfd.organization_id
                and icfd.feature_name = 'eor_benefits_life_insurance'
    where acc.eor_contracts_active > 0
    group by all
),

eor__eor_benefits_life_insurance_cte2 as ( -- final calculation for EOR life insurance Benefit Feature metrics
    select
        date,
        organization_id,
        feature_category,
        feature_name,
        'eor_contracts_w_life_insurance_benefit' as input_metric_1_name,
        'eor_contracts_active' as input_metric_2_name,
        'pct_active_eor_contracts_w_life_insurance_benefit' as output_metric_name,
        count_eor_contracts_w_life_insurance_benefit as input_metric_1,
        eor_contracts_active as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric != 0 and output_metric < .30 then 'early_adoption'
            when output_metric >= .30 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted

    from eor__eor_benefits_life_insurance_cte1
),

eor__eor_benefits_pension_cte1 as ( -- initial aggregation for EOR pension Benefit Feature metrics
    select
        acc.date,
        acc.organization_id::string as organization_id,
        'eor' as feature_category,
        'eor_benefits_pension' as feature_name,
        count(distinct case when icfd.feature_name = 'eor_benefits_pension' then icfd.contract_id end)
            as count_eor_contracts_w_pension_benefit,
        max(acc.eor_contracts_active) as eor_contracts_active
    from active_contract_counts as acc
        left join {{ ref('int_contract_features_daily') }} as icfd
            on
                acc.date = icfd.date
                and acc.organization_id = icfd.organization_id
                and icfd.feature_name = 'eor_benefits_pension'
    where acc.eor_contracts_active > 0
    group by all
),

eor__eor_benefits_pension_cte2 as ( -- final calculation for EOR pension Benefit Feature metrics
    select
        date,
        organization_id,
        feature_category,
        feature_name,
        'eor_contracts_w_pension_benefit' as input_metric_1_name,
        'eor_contracts_active' as input_metric_2_name,
        'pct_active_eor_contracts_w_pension_benefit' as output_metric_name,
        count_eor_contracts_w_pension_benefit as input_metric_1,
        eor_contracts_active as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric != 0 and output_metric < .30 then 'early_adoption'
            when output_metric >= .30 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted

    from eor__eor_benefits_pension_cte1
),

eor__eor_benefits_meal_voucher_cte1 as ( -- initial aggregation for EOR meal_voucher Benefit Feature metrics
    select
        acc.date,
        acc.organization_id::string as organization_id,
        'eor' as feature_category,
        'eor_benefits_meal_voucher' as feature_name,
        count(distinct case when icfd.feature_name = 'eor_benefits_meal_voucher' then icfd.contract_id end)
            as count_eor_contracts_w_meal_voucher_benefit,
        max(acc.eor_contracts_active) as eor_contracts_active
    from active_contract_counts as acc
        left join {{ ref('int_contract_features_daily') }} as icfd
            on
                acc.date = icfd.date
                and acc.organization_id = icfd.organization_id
                and icfd.feature_name = 'eor_benefits_meal_voucher'
    where acc.eor_contracts_active > 0
    group by all
),

eor__eor_benefits_meal_voucher_cte2 as ( -- final calculation for EOR meal_voucher Benefit Feature metrics
    select
        date,
        organization_id,
        feature_category,
        feature_name,
        'eor_contracts_w_meal_voucher_benefit' as input_metric_1_name,
        'eor_contracts_active' as input_metric_2_name,
        'pct_active_eor_contracts_w_meal_voucher_benefit' as output_metric_name,
        count_eor_contracts_w_meal_voucher_benefit as input_metric_1,
        eor_contracts_active as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric != 0 and output_metric < .30 then 'early_adoption'
            when output_metric >= .30 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted

    from eor__eor_benefits_meal_voucher_cte1
),

eor__eor_benefits_mental_health_cte1 as ( -- initial aggregation for EOR mental_health Benefit Feature metrics
    select
        acc.date,
        acc.organization_id::string as organization_id,
        'eor' as feature_category,
        'eor_benefits_mental_health' as feature_name,
        count(distinct case when icfd.feature_name = 'eor_benefits_mental_health' then icfd.contract_id end)
            as count_eor_contracts_w_mental_health_benefit,
        max(acc.eor_contracts_active) as eor_contracts_active
    from active_contract_counts as acc
        left join {{ ref('int_contract_features_daily') }} as icfd
            on
                acc.date = icfd.date
                and acc.organization_id = icfd.organization_id
                and icfd.feature_name = 'eor_benefits_mental_health'
    where acc.eor_contracts_active > 0
    group by all
),

eor__eor_benefits_mental_health_cte2 as ( -- final calculation for EOR mental_health Benefit Feature metrics
    select
        date,
        organization_id,
        feature_category,
        feature_name,
        'eor_contracts_w_mental_health_benefit' as input_metric_1_name,
        'eor_contracts_active' as input_metric_2_name,
        'pct_active_eor_contracts_w_mental_health_benefit' as output_metric_name,
        count_eor_contracts_w_mental_health_benefit as input_metric_1,
        eor_contracts_active as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric != 0 and output_metric < .30 then 'early_adoption'
            when output_metric >= .30 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted

    from eor__eor_benefits_mental_health_cte1
),

eor__eor_early_invoicing__cte as ( -- final calculation for EOR Early Invoicing Feature metrics
    select
        cc.reporting_date as date,
        cc.organization_id,
        'eor' as feature_category,
        'eor_early_invoicing' as feature_name,
        'count_quotes_w_early_invoice_enabled_90d' as input_metric_1_name,
        'total_quotes_90d' as input_metric_2_name,
        'pct_quotes_w_early_invoice_enabled_90d' as output_metric_name,
        coalesce(iofd.metric_result, 0) as input_metric_1,
        max(cc.total_eor_contracts_90d) as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric >= .3 then 'adopted'
            when output_metric >= .1 then 'early_adoption'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from contract_counts as cc
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                cc.reporting_date = iofd.reporting_date
                and cc.organization_id = iofd.organization_id
                and iofd.feature_name = 'eor_early_invoicing'
    where
        cc.total_eor_contracts_90d > 0
    group by all
),

eor__eor_onboarding_job_templates__cte as ( -- final calculation for EOR Onboarding Job Template metrics
    select
        cc.reporting_date as date,
        cc.organization_id,
        'eor' as feature_category,
        'eor_onboarding_job_templates' as feature_name,
        'count_quotes_used_template_90d' as input_metric_1_name,
        'total_quotes_90d' as input_metric_2_name,
        'pct_quotes_used_template_90d' as output_metric_name,
        coalesce(iofd.metric_result, 0) as input_metric_1,
        max(cc.total_eor_contracts_90d) as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric >= .2 then 'adopted'
            when output_metric >= .1 then 'early_adoption'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from contract_counts as cc
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                cc.reporting_date = iofd.reporting_date
                and cc.organization_id = iofd.organization_id
                and iofd.feature_name = 'eor_onboarding_job_templates'
    where
        cc.total_eor_contracts_90d > 0
    group by all
),

eor__eor_onboarding_quote_automation__cte as ( -- final calculation for EOR Quote Automation Feature metrics
    select
        cc.reporting_date as date,
        cc.organization_id,
        'eor' as feature_category,
        'eor_onboarding_quote_automation' as feature_name,
        'count_quotes_pass_automation_90d' as input_metric_1_name,
        'total_quotes_90d' as input_metric_2_name,
        'pct_quotes_pass_automation_90d' as output_metric_name,
        coalesce(iofd.metric_result, 0) as input_metric_1,
        max(cc.total_eor_contracts_90d) as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric >= .6 then 'adopted'
            when output_metric >= .3 then 'early_adoption'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from contract_counts as cc
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                cc.reporting_date = iofd.reporting_date
                and cc.organization_id = iofd.organization_id
                and iofd.feature_name = 'eor_onboarding_quote_automation'
    where
        cc.total_eor_contracts_90d > 0
    group by all
),

-- final calculation for EOR Termination In-Platform Signature for Client Feature metrics
eor__eor_termination_documents_signed_in_platform_client__cte as (
    select
        cc.reporting_date as date,
        cc.organization_id,
        'eor' as feature_category,
        'eor_termination_documents_signed_in_platform_client' as feature_name,
        'count_terminations_sign_off_in_platform_client_90d' as input_metric_1_name,
        'total_terminations_sign_off_client_90d' as input_metric_2_name,
        'pct_terminations_sign_off_in_platform_client_90d' as output_metric_name,
        coalesce(iofd.metric_result, 0) as input_metric_1,
        max(cc.total_terminated_eor_contracts_90d) as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric >= .6 then 'adopted'
            when output_metric >= .3 then 'early_adoption'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from contract_counts as cc
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                cc.reporting_date = iofd.reporting_date
                and cc.organization_id = iofd.organization_id
                and iofd.feature_name = 'eor_termination_documents_signed_in_platform_client'
    where
        cc.total_terminated_eor_contracts_90d > 0
    group by all
),

-- final calculation for EOR Termination In-Platform Signature for Employee Feature metrics
eor__eor_termination_documents_signed_in_platform_employee__cte as (
    select
        cc.reporting_date as date,
        cc.organization_id,
        'eor' as feature_category,
        'eor_termination_documents_signed_in_platform_employee' as feature_name,
        'count_terminations_sign_off_in_platform_employee_90d' as input_metric_1_name,
        'total_terminations_sign_off_employee_90d' as input_metric_2_name,
        'pct_terminations_sign_off_in_platform_employee_90d' as output_metric_name,
        coalesce(iofd.metric_result, 0) as input_metric_1,
        max(cc.total_terminated_eor_contracts_90d) as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric >= .7 then 'adopted'
            when output_metric >= .4 then 'early_adoption'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from contract_counts as cc
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                cc.reporting_date = iofd.reporting_date
                and cc.organization_id = iofd.organization_id
                and iofd.feature_name = 'eor_termination_documents_signed_in_platform_employee'
    where
        cc.total_terminated_eor_contracts_90d > 0
    group by all
),

-- final calculation for Organizations using the EOR Cost Calculator
eor__eor_cost_calculator__cte1 as ( -- final calculation for EOR Cost Calculator Usage
    select
        acc.date as date,
        acc.organization_id,
        'eor' as feature_category,
        'eor_cost_calculator' as feature_name,
        'is_org_an_eor_cost_calculator_user' as input_metric_1_name,
        'orgs_with_active_eor_contracts' as input_metric_2_name,
        'is_org_an_eor_cost_calculator_user' as output_metric_name,
        coalesce(iofd.metric_result, 0) as input_metric_1,
        1::integer as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric > 0 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from active_contract_counts as acc
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                acc.date = iofd.reporting_date
                and acc.organization_id = iofd.organization_id
                and iofd.feature_name = 'eor_cost_calculator'
    where
        acc.date >= '2024-08-27' -- This is when data was made available for contract being created through cost calculator
        and acc.eor_contracts_active > 0
    group by all
),

-- final calculation for Organizations using EOR Custom Employment Agreements
eor__eor_custom_employee_agreements__cte1 as ( -- final calculation for EOR CUstom Employee Agreements
    select
        acc.date as date,
        acc.organization_id,
        'eor' as feature_category,
        'eor_custom_employee_agreements' as feature_name,
        'is_org_using_custom_ea' as input_metric_1_name,
        'orgs_with_active_eor_contracts' as input_metric_2_name,
        'is_org_using_custom_ea' as output_metric_name,
        coalesce(iofd.metric_result, 0) as input_metric_1,
        1::integer as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric > 0 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from active_contract_counts as acc
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                acc.date = iofd.reporting_date
                and acc.organization_id = iofd.organization_id
                and iofd.feature_name = 'eor_custom_employee_agreements'
    where
        acc.eor_contracts_active > 0
    group by all
),

-- final calculation for EOR Contracts with AI Passport Validation
eor__eor_onboarding_ai_passport_validation__cte1 as ( -- final calculation for EOR Onboarding Job Template metrics
    select
        cc.reporting_date as date,
        cc.organization_id,
        'eor' as feature_category,
        'eor_onboarding_ai_passport_validation' as feature_name,
        'count_eor_contracts_w_ai_passport_validation' as input_metric_1_name,
        'total_quotes_90d' as input_metric_2_name,
        'pct_eor_contracts_with_ai_validation_passport_90d' as output_metric_name,
        coalesce(iofd.metric_result, 0) as input_metric_1,
        max(cc.total_eor_contracts_90d) as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric >= .7 then 'adopted'
            when output_metric >= .4 then 'early_adoption'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from contract_counts as cc
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                cc.reporting_date = iofd.reporting_date
                and cc.organization_id = iofd.organization_id
                and iofd.feature_name = 'eor_onboarding_ai_passport_validation'
    where
        cc.total_eor_contracts_90d > 0
    group by all
),

-- final calculation for EOR Time Off Requests
eor__eor_time_off_request__cte1 as ( -- final calculation for Time Off Requests
    select
        acc.date as date,
        acc.organization_id,
        'eor' as feature_category,
        'eor_time_off_request' as feature_name,
        'count_eor_contracts_with_time_off_requested' as input_metric_1_name,
        'eor_contracts_active' as input_metric_2_name,
        'pct_eor_contracts_with_time_off_requested' as output_metric_name,
        coalesce(iofd.metric_result, 0) as input_metric_1,
        acc.eor_contracts_active as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric >= .7 then 'adopted'
            when output_metric >= .4 then 'early_adoption'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from active_contract_counts as acc
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                acc.date = iofd.reporting_date
                and acc.organization_id = iofd.organization_id
                and iofd.feature_name = 'eor_time_off_request'
    where
        acc.eor_contracts_active > 0
    group by all
),

-- final calculation for Organizations using the Entity Calculator
eor__eor_own_entity_calculator__cte1 as ( -- final calculation for EOR Entity Calculator Usage
    select
        acc.date as date,
        acc.organization_id,
        'eor' as feature_category,
        'eor_own_entity_calculator' as feature_name,
        'is_org_an_entity_calculator_user' as input_metric_1_name,
        'orgs_with_active_eor_contracts' as input_metric_2_name,
        'is_org_using_entity_calculator' as output_metric_name,
        coalesce(iofd.metric_result, 0) as input_metric_1,
        1::integer as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric > 0 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from active_contract_counts as acc
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                acc.date = iofd.reporting_date
                and acc.organization_id = iofd.organization_id
                and iofd.feature_name = 'eor_own_entity_calculator'
    where
        acc.eor_contracts_active > 0
    group by all
),

-- final calculation for Organizations using the EOR Offboarding Cost Calculator
eor__eor_offboarding_cost_calculator__cte1 as ( -- final calculation for EOR Offboarding Cost Calculator Usage
    select
        acc.date as date,
        acc.organization_id,
        'eor' as feature_category,
        'eor_offboarding_cost_calculator' as feature_name,
        'is_org_an_offboarding_cost_calculator_user' as input_metric_1_name,
        'orgs_with_active_eor_contracts' as input_metric_2_name,
        'is_org_an_offboarding_cost_calculator_user' as output_metric_name,
        coalesce(iofd.metric_result, 0) as input_metric_1,
        1::integer as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric > 0 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from active_contract_counts as acc
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                acc.date = iofd.reporting_date
                and acc.organization_id = iofd.organization_id
                and iofd.feature_name = 'eor_offboarding_cost_calculator'
    where
        acc.eor_contracts_active > 0
    group by all
),

-- final calculation for Organizations using the EOR Bulk Cost Calculator
eor__eor_bulk_cost_calculator__cte1 as ( -- final calculation for EOR Bulk Cost Calculator Usage
    select
        acc.date as date,
        acc.organization_id,
        'eor' as feature_category,
        'eor_bulk_cost_calculator' as feature_name,
        'is_org_a_bulk_cost_calculator_user' as input_metric_1_name,
        'orgs_with_active_eor_contracts' as input_metric_2_name,
        'is_org_a_bulk_cost_calculator_user' as output_metric_name,
        coalesce(iofd.metric_result, 0) as input_metric_1,
        1::integer as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric > 0 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from active_contract_counts as acc
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                acc.date = iofd.reporting_date
                and acc.organization_id = iofd.organization_id
                and iofd.feature_name = 'eor_bulk_cost_calculator'
    where
        acc.eor_contracts_active > 0
    group by all
),

fintech__automated_payments as (
    select
        acc.date,
        acc.organization_id,
        'fintech' as feature_category,
        'client_payment_automated_payments' as feature_name,
        'count_orgs_w_automated_payments' as metric_name,
        'orgs_active' as input_metric_2_name,
        'pct_orgs_w_automated_payments' as output_metric_name,
        coalesce(iofd.metric_result, 0) as input_metric_1,
        1::integer as input_metric_2,
        input_metric_1 / input_metric_2 as output_metric,
        case
            when input_metric_1 > 0 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from active_contract_counts as acc
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                acc.organization_id = iofd.organization_id
                and acc.date = iofd.reporting_date
                and iofd.feature_name = 'client_payment_automated_payments'
    where acc.total_contracts_active > 0
),

fintech__automated_billing as (
    select
        acc.date,
        acc.organization_id,
        'fintech' as feature_category,
        'client_payment_automated_billing' as feature_name,
        'count_orgs_w_automated_billing' as metric_name,
        'orgs_active' as input_metric_2_name,
        'pct_orgs_w_autobilling' as output_metric_name,
        coalesce(iofd.metric_result, 0) as input_metric_1,
        1::integer as input_metric_2,
        input_metric_1 / input_metric_2 as output_metric,
        case
            when input_metric_1 > 0 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from active_contract_counts as acc
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                acc.organization_id = iofd.organization_id
                and acc.date = iofd.reporting_date
                and iofd.feature_name = 'client_payment_automated_billing'
    where acc.total_contracts_active > 0
),

fintech__deel_billing_credits__cte1 as (
    select
        acc.date,
        acc.organization_id::string as organization_id,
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
    from active_contract_counts as acc
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                acc.organization_id = iofd.organization_id
                and iofd.feature_name = 'client_payment_billing_credits'
    where acc.total_contracts_active > 0
    qualify
        row_number() over (partition by acc.date, acc.organization_id order by iofd.metric_result desc nulls last) = 1
),

fintech__client_payment_prefunding__cte1 as (
    select
        acc.date,
        acc.organization_id::string as organization_id,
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
    from active_contract_counts as acc
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                acc.organization_id = iofd.organization_id
                and iofd.feature_name = 'client_payment_prefunding'
    where acc.total_contracts_active > 0
    qualify
        row_number() over (partition by acc.date, acc.organization_id order by iofd.metric_result desc nulls last) = 1
),

fintech__client_payment_netx_fee__cte1 as (
    select
        acc.date,
        acc.organization_id::string as organization_id,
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
    from active_contract_counts as acc
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                acc.organization_id = iofd.organization_id
                and iofd.feature_name = 'client_payment_netx_fee'
    where acc.total_contracts_active > 0
    qualify
        row_number() over (partition by acc.date, acc.organization_id order by iofd.metric_result desc nulls last) = 1
),

deel_ai__conversations__cte1 as (
    select
        acc.date,
        acc.organization_id::string as organization_id,
        'connectivity' as feature_category,
        'deel_ai' as feature_name,
        'count_deel_ai_conversations_last_30_days' as input_metric_1_name,
        'orgs_active' as input_metric_2_name,
        'pct_orgs_has_deel_ai_conversation_last_30_days' as output_metric_name,
        sum(iofd.metric_result)
            over (partition by acc.organization_id order by acc.date rows between 29 preceding and current row)
            as input_metric_1,
        1::integer as input_metric_2,
        case when input_metric_1 >= 1 then 1 end / input_metric_2 as output_metric,
        case
            when output_metric >= 1 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted

    from active_contract_counts as acc
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                acc.date = iofd.reporting_date
                and acc.organization_id = iofd.organization_id
                and iofd.feature_name = 'deel_ai'
    where acc.total_contracts_active > 0
    qualify
        row_number() over (partition by acc.date, acc.organization_id order by iofd.metric_result desc nulls last) = 1
),

integrations__integration_categories__count_active_orgs__cte1 as (
    select
        acc.date,
        acc.organization_id::string as organization_id,
        'connectivity' as feature_category,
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
    from active_contract_counts as acc
        cross join (
            select distinct
                feature_name,
                metric_name
            from {{ ref('int_organization_features_daily') }}
            where feature_category = 'integrations'
        ) as integration_features
        left join {{ ref('int_organization_features_daily') }} as integrations
            on
                acc.date = integrations.reporting_date
                and acc.organization_id = integrations.organization_id
                and integration_features.feature_name = integrations.feature_name
    where true
    -- explicitly only include the integration features that have been added in manual_product_feature_ssot source table
    and integration_features.feature_name in (
        'integrations_equity',
        'integrations_company_communications',
        'integrations_ats',
        'integrations_internal',
        'integrations_accounting',
        'integrations_expense_management',
        'integrations_calendar',
        'integrations_hris',
        'integrations_sso'
    )
    and acc.total_contracts_active > 0
),

api__api_requests__cte1 as (
    select
        acc.date,
        acc.organization_id::string as organization_id,
        'connectivity' as feature_category,
        'api_requests' as feature_name,
        'count_active_api_adopted_org' as input_metric_1_name,
        'orgs_active' as input_metric_2_name,
        'pct_orgs_adopted_api' as output_metric_name,
        coalesce(iofd.metric_result, 0) as input_metric_1,
        1::integer as input_metric_2,
        input_metric_1 / input_metric_2 as output_metric,
        case
            when iofd.metric_result is not null then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(iofd.metric_result is not null, false) as is_adopted

    from active_contract_counts as acc
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                acc.date = iofd.reporting_date
                and acc.organization_id = iofd.organization_id
                and iofd.feature_name = 'api_requests'
    where acc.total_contracts_active > 0
    qualify
        row_number() over (partition by acc.date, acc.organization_id order by iofd.metric_result desc nulls last) = 1
),

contracts__contracts_provided_equipment_cte1 as (
    select
        acc.date,
        acc.organization_id::string as organization_id,
        'contracts' as feature_category,
        'contracts_provided_equipment' as feature_name,
        count(distinct case when icfd.feature_name = 'contracts_provided_equipment' then icfd.contract_id end)
            as count_contracts_w_provided_equipment,
        max(acc.total_contracts_active) as total_contracts_active
    from active_contract_counts as acc
        left join {{ ref('int_contract_features_daily') }} as icfd
            on
                acc.date = icfd.date
                and acc.organization_id = icfd.organization_id
                and icfd.feature_name = 'contracts_provided_equipment'
    where acc.total_contracts_active > 0
    group by all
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
        acc.date,
        acc.organization_id::string as organization_id,
        'contracts' as feature_category,
        'contracts_hofy_equipment' as feature_name,
        count(distinct case when icfd.feature_name = 'contracts_hofy_equipment' then icfd.contract_id end)
            as count_contracts_w_hofy_equipment,
        max(acc.total_contracts_active) as total_contracts_active
    from active_contract_counts as acc
        left join {{ ref('int_contract_features_daily') }} as icfd
            on
                acc.date = icfd.date
                and acc.organization_id = icfd.organization_id
                and icfd.feature_name = 'contracts_hofy_equipment'
    where acc.total_contracts_active > 0
    group by all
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
        acc.date,
        acc.organization_id::string as organization_id,
        'contracts' as feature_category,
        'contracts_travel_insurance' as feature_name,
        count(distinct case when icfd.feature_name = 'contracts_travel_insurance' then icfd.contract_id end)
            as count_contracts_w_travel_insuarnce,
        max(acc.ic_shielded_contracts_active) as ic_shielded_contracts_active,
        max(acc.eor_contracts_active) as eor_contracts_active
    from active_contract_counts as acc
        left join {{ ref('int_contract_features_daily') }} as icfd
            on
                acc.date = icfd.date
                and acc.organization_id = icfd.organization_id
                and icfd.feature_name = 'contracts_travel_insurance'
    where
        acc.ic_shielded_contracts_active > 0
        or acc.eor_contracts_active > 0
    group by all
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

contracts__contracts_ic_health_insurance_cte1 as (
    select
        acc.date,
        acc.organization_id::string as organization_id,
        'contracts' as feature_category,
        'contracts_ic_health_insurance' as feature_name,
        sum(icfd.metric_result) as count_contracts_w_ic_health_insurance,
        acc.ic_contracts_active as ic_contracts_active
    from active_contract_counts as acc
        left join {{ ref('int_contract_features_daily') }} as icfd
            on
                acc.date = icfd.date
                and acc.organization_id = icfd.organization_id
                and icfd.feature_name = 'contracts_ic_health_insurance'
    where
        acc.ic_contracts_active > 0
    group by all
),

contracts__contracts_ic_health_insurance_cte2 as (
    select
        date,
        organization_id,
        feature_category,
        feature_name,
        'active_contracts_with_ic_health_insurance' as input_metric_1_name,
        'active_ic_contracts' as input_metric_2_name,
        'pct_active_ic_contracts_with_health_insurance' as output_metric_name,
        count_contracts_w_ic_health_insurance as input_metric_1,
        ic_contracts_active as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric != 0 and output_metric < .05 then 'early_adoption'
            when output_metric >= .05 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted

    from contracts__contracts_ic_health_insurance_cte1
),


contracts__contracts_wework_cte1 as (
    select
        acc.date,
        acc.organization_id::string as organization_id,
        'contracts' as feature_category,
        'contracts_wework' as feature_name,
        count(distinct case when icfd.feature_name = 'contracts_wework' then icfd.contract_id end)
            as count_contracts_w_wework_pass,
        max(acc.total_contracts_active) as total_contracts_active
    from active_contract_counts as acc
        left join {{ ref('int_contract_features_daily') }} as icfd
            on
                acc.date = icfd.date
                and acc.organization_id = icfd.organization_id
                and icfd.feature_name = 'contracts_wework'
    where
        acc.total_contracts_active > 0
    group by all
),

contracts__contracts_wework_cte2 as (
    select
        date,
        organization_id,
        feature_category,
        feature_name,
        'active_contracts_with_wework_pass' as input_metric_1_name,
        'total_active_contracts' as input_metric_2_name,
        'pct_active_contracts_with_wework' as output_metric_name,
        count_contracts_w_wework_pass as input_metric_1,
        total_contracts_active as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric != 0 and output_metric < .05 then 'early_adoption'
            when output_metric >= .05 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted

    from contracts__contracts_wework_cte1
),

contracts__contracts_multiple_signatories_adoption_cte as (
    select
        acc.date,
        acc.organization_id::string as organization_id,
        'contracts' as feature_category,
        'contracts_multiple_signatories_adoption' as feature_name,
        'active_ic_contracts_with_multiple_signatories' as input_metric_1_name,
        'active_ic_contracts' as input_metric_2_name,
        'pct_active_ic_contracts_with_multiple_signatories' as output_metric_name,
        icfd.metric_result as input_metric_1,
        max(acc.ic_contracts_active) as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric != 0 and output_metric < .05 then 'early_adoption'
            when output_metric >= .05 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from active_contract_counts as acc
        left join {{ ref('int_contract_features_daily') }} as icfd
            on
                acc.date = icfd.date
                and acc.organization_id = icfd.organization_id
                and icfd.feature_name = 'contracts_multiple_signatories_adoption'
    where
        acc.ic_contracts_active > 0
    group by all
),

contracts__contracts_multiple_signatories_enablement_cte as (
    select
        acc.date,
        acc.organization_id::string as organization_id,
        'contracts' as feature_category,
        'contracts_multiple_signatories_enablement' as feature_name,
        'orgs_w_multiple_signatories_toggle' as input_metric_1_name,
        'active_ic_orgs' as input_metric_2_name,
        'pct_ic_orgs_w_multiple_signatories_toggle' as output_metric_name,
        iofd.metric_result as input_metric_1,
        1::integer as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric != 0 and output_metric < .05 then 'early_adoption'
            when output_metric >= .05 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from active_contract_counts as acc
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                acc.date = iofd.reporting_date
                and acc.organization_id = iofd.organization_id
                and iofd.feature_name = 'contracts_multiple_signatories_enablement'
    where acc.ic_contracts_active > 0
    group by all
),


contracts__contracts_approval_policies_cte as (
    select
        acc.date,
        acc.organization_id::string as organization_id,
        'contracts' as feature_category,
        'contracts_approval_policies' as feature_name,
        'active_ic_contracts_with_approval_policies' as input_metric_1_name,
        'active_ic_contracts' as input_metric_2_name,
        'pct_active_ic_contracts_with_approval_policies' as output_metric_name,
        icfd.metric_result as input_metric_1,
        max(acc.ic_contracts_active) as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric != 0 and output_metric < .05 then 'early_adoption'
            when output_metric >= .05 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from active_contract_counts as acc
        left join {{ ref('int_contract_features_daily') }} as icfd
            on
                acc.date = icfd.date
                and acc.organization_id = icfd.organization_id
                and icfd.feature_name = 'contracts_approval_policies'
    where
        acc.ic_contracts_active > 0
    group by all
),

contracts__contracts_invoicing_policies_cte as (
    select
        acc.date,
        acc.organization_id::string as organization_id,
        'contracts' as feature_category,
        'contracts_invoicing_policies' as feature_name,
        'active_ic_contracts_with_invoicing_policies' as input_metric_1_name,
        'active_ic_contracts' as input_metric_2_name,
        'pct_active_ic_contracts_with_invoicing_policies' as output_metric_name,
        icfd.metric_result as input_metric_1,
        max(acc.ic_contracts_active) as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric != 0 and output_metric < .05 then 'early_adoption'
            when output_metric >= .05 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from active_contract_counts as acc
        left join {{ ref('int_contract_features_daily') }} as icfd
            on
                acc.date = icfd.date
                and acc.organization_id = icfd.organization_id
                and icfd.feature_name = 'contracts_invoicing_policies'
    where
        acc.ic_contracts_active > 0
    group by all
),

contracts__contracts_ai_sow_cte as (
    select
        acc.date,
        acc.organization_id::string as organization_id,
        'contracts' as feature_category,
        'contracts_ai_sow' as feature_name,
        'active_ic_contracts_with_ai_sow' as input_metric_1_name,
        'active_ic_contracts' as input_metric_2_name,
        'pct_active_ic_contracts_with_ai_sow' as output_metric_name,
        icfd.metric_result as input_metric_1,
        max(acc.ic_contracts_active) as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric != 0 and output_metric < .05 then 'early_adoption'
            when output_metric >= .05 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from active_contract_counts as acc
        left join {{ ref('int_contract_features_daily') }} as icfd
            on
                acc.date = icfd.date
                and acc.organization_id = icfd.organization_id
                and icfd.feature_name = 'contracts_ai_sow'
    where
        acc.ic_contracts_active > 0
    group by all
),

hr__deel_hr_time_off__cte1 as ( -- final calculation for Deel HR Time Off metrics
    select
        acc.date,
        acc.organization_id,
        'hr' as feature_category,
        'deel_hr_time_off' as feature_name,
        'count_time_off_recipients_180d' as input_metric_1_name,
        'contracts_active' as input_metric_2_name,
        'pct_active_workers_requested_time_off_180d' as output_metric_name,
        coalesce(iofd.metric_result, 0) as input_metric_1,
        max(acc.total_contracts_active) as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric >= .2 then 'adopted'
            when output_metric > 0 then 'early_adoption' -- Confirm with Penko
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from active_contract_counts as acc
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                acc.date = iofd.reporting_date
                and acc.organization_id = iofd.organization_id
                and iofd.feature_name = 'deel_hr_time_off'
    where acc.total_contracts_active > 0
    group by all
),

deel_engage__assignments__cte1 as (
    select
        acc.date,
        acc.organization_id::string as organization_id,
        'deel_engage' as feature_category,
        'deel_engage_adoption' as feature_name,
        'count_deel_engage_assignments_last_90_days' as input_metric_1_name,
        null as input_metric_2_name,
        input_metric_1_name as output_metric_name,
        sum(iofd.metric_result) as input_metric_1,
        null as input_metric_2,
        input_metric_1 as output_metric,
        case
            when input_metric_1 between 0 and 2 then 'no adoption'
            when input_metric_1 between 3 and 9 then 'early adopters'
            when input_metric_1 >= 10 then 'adopted'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from active_contract_counts as acc
        inner join {{ ref('int_organization_features_daily') }} as iofd
            on
                acc.date between iofd.reporting_date - interval '90 days' and iofd.reporting_date
                and acc.organization_id = iofd.organization_id
                and iofd.feature_name = 'deel_engage_adoption'
    group by all
),

deel_engage__enabled__cte1 as (
    select
        acc.date,
        acc.organization_id::string as organization_id,
        'deel_engage' as feature_category,
        'deel_engage_enabled' as feature_name,
        'is_org_deel_engage_enabled' as input_metric_1_name,
        'orgs_active' as input_metric_2_name,
        'is_org_deel_engage_enabled' as output_metric_name,
        coalesce(iofd.metric_result, 0) as input_metric_1,
        1::integer as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric = 1 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from active_contract_counts as acc
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                acc.date = iofd.reporting_date
                and acc.organization_id = iofd.organization_id
                and iofd.feature_name = 'deel_engage_enabled'
    where
        acc.total_contracts_active > 0
    group by all
),

hr__deel_hr_time_off_usage__cte1 as ( -- final calculation for Deel HR Time Off metrics
    select
        acc.date,
        acc.organization_id,
        'hr' as feature_category,
        'deel_hr_time_off_usage' as feature_name,
        'count_time_off_uses_30d' as input_metric_1_name,
        'orgs_active' as input_metric_2_name,
        'count_time_off_uses_30d' as output_metric_name,
        coalesce(iofd.metric_result, 0) as input_metric_1,
        1::integer as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric >= 1 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from active_contract_counts as acc
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                acc.date = iofd.reporting_date
                and acc.organization_id = iofd.organization_id
                and iofd.feature_name = 'deel_hr_time_off_usage'
    where acc.total_contracts_active > 0
    group by all
),

hr__deel_hr_mass_editing__cte1 as ( -- final calculation for Deel HR Mass Editing metrics
    select
        acc.date,
        acc.organization_id,
        'hr' as feature_category,
        'deel_hr_mass_editing' as feature_name,
        'count_mass_edits_30d' as input_metric_1_name,
        'orgs_active' as input_metric_2_name,
        'count_mass_edits_30d' as output_metric_name,
        coalesce(iofd.metric_result, 0) as input_metric_1,
        1::integer as input_metric_2,
        input_metric_1 / input_metric_2 as output_metric,
        case
            when output_metric >= 1 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from active_contract_counts as acc
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                acc.date = iofd.reporting_date
                and acc.organization_id = iofd.organization_id
                and iofd.feature_name = 'deel_hr_mass_editing'
    where acc.total_contracts_active > 0
    group by all
),

hr__deel_hr_workflows_engagement__cte1 as ( -- final calculation for Deel HR Workflow metrics
    select
        acc.date,
        acc.organization_id,
        'hr' as feature_category,
        'deel_hr_workflows_engagement' as feature_name,
        'count_workflows_30d' as input_metric_1_name,
        'orgs_active' as input_metric_2_name,
        'count_workflows_30d' as output_metric_name,
        coalesce(iofd.metric_result, 0) as input_metric_1,
        1::integer as input_metric_2,
        input_metric_1 / input_metric_2 as output_metric,
        case
            when output_metric >= 1 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from active_contract_counts as acc
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                acc.date = iofd.reporting_date
                and acc.organization_id = iofd.organization_id
                and iofd.feature_name = 'deel_hr_workflows_engagement'
    where acc.total_contracts_active > 0
    group by all
),

hr__deel_hr_workflows_adoption__cte1 as ( -- Deel HR Workflow adoption
    select
        acc.date,
        acc.organization_id,
        'hr' as feature_category,
        'deel_hr_workflows_adoption' as feature_name,
        'count_active_workflows' as input_metric_1_name,
        'orgs_active' as input_metric_2_name,
        'count_active_workflows' as output_metric_name,
        coalesce(iofd.metric_result, 0) as input_metric_1,
        1::integer as input_metric_2,
        input_metric_1 / input_metric_2 as output_metric,
        case
            when output_metric != 0 and output_metric < 2 then 'early_adoption'
            when output_metric >= 2 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from active_contract_counts as acc
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                acc.date = iofd.reporting_date
                and acc.organization_id = iofd.organization_id
                and iofd.feature_name = 'deel_hr_workflows_adoption'
    where acc.total_contracts_active > 0
    group by all
),

hr__deel_hr_direct_employee_onboarding__cte1 as ( -- final calculation for Deel Direct Employee Onboarding metrics
    select
        acc.date,
        acc.organization_id,
        'hr' as feature_category,
        'deel_hr_direct_employee_onboarding' as feature_name,
        'count_direct_employees_onboarded_30d' as input_metric_1_name,
        'orgs_active' as input_metric_2_name,
        'count_direct_employees_onboarded_30d' as output_metric_name,
        coalesce(iofd.metric_result, 0) as input_metric_1,
        1::integer as input_metric_2,
        input_metric_1 / input_metric_2 as output_metric,
        case
            when output_metric >= 1 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from active_contract_counts as acc
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                acc.date = iofd.reporting_date
                and acc.organization_id = iofd.organization_id
                and iofd.feature_name = 'deel_hr_direct_employee_onboarding'
    where acc.total_contracts_active > 0
    group by all
),

hr__deel_hr_direct_employee_offboarding__cte1 as ( -- final calculation for Deel Direct Employee Offboarding metrics
    select
        acc.date,
        acc.organization_id,
        'hr' as feature_category,
        'deel_hr_direct_employee_offboarding' as feature_name,
        'count_direct_employees_offboarded_30d' as input_metric_1_name,
        'orgs_active' as input_metric_2_name,
        'count_direct_employees_offboarded_30d' as output_metric_name,
        coalesce(iofd.metric_result, 0) as input_metric_1,
        1::integer as input_metric_2,
        input_metric_1 / input_metric_2 as output_metric,
        case
            when output_metric >= 1 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from active_contract_counts as acc
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                acc.date = iofd.reporting_date
                and acc.organization_id = iofd.organization_id
                and iofd.feature_name = 'deel_hr_direct_employee_offboarding'
    where acc.total_contracts_active > 0
    group by all
),

hr__deel_hr_direct_employee_logins__cte1 as ( -- final calculation for Deel Direct Employee Logins metrics
    select
        acc.date,
        acc.organization_id,
        'hr' as feature_category,
        'deel_hr_direct_employee_logins' as feature_name,
        'count_direct_employee_logins_30d' as input_metric_1_name,
        'orgs_active' as input_metric_2_name,
        'count_direct_employee_logins_30d' as output_metric_name,
        coalesce(iofd.metric_result, 0) as input_metric_1,
        1::integer as input_metric_2,
        input_metric_1 / input_metric_2 as output_metric,
        case
            when output_metric >= 1 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from active_contract_counts as acc
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                acc.date = iofd.reporting_date
                and acc.organization_id = iofd.organization_id
                and iofd.feature_name = 'deel_hr_direct_employee_logins'
    where acc.total_contracts_active > 0
    group by all
),

hr__deel_hr_dashboards__cte1 as ( -- final calculation for Deel Direct Employee Onboarding metrics
    select
        acc.date,
        acc.organization_id,
        'hr' as feature_category,
        'deel_hr_dashboards' as feature_name,
        'count_dashboard_usage_30d' as input_metric_1_name,
        'orgs_active' as input_metric_2_name,
        'count_dashboard_usage_30d' as output_metric_name,
        coalesce(iofd.metric_result, 0) as input_metric_1,
        1::integer as input_metric_2,
        input_metric_1 / input_metric_2 as output_metric,
        case
            when output_metric >= 1 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from active_contract_counts as acc
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                acc.date = iofd.reporting_date
                and acc.organization_id = iofd.organization_id
                and iofd.feature_name = 'deel_hr_dashboards'
    where acc.total_contracts_active > 0
    group by all
),

hr__deel_hr_custom_reports__cte1 as (

    select
        acc.date,
        acc.organization_id,
        'hr' as feature_category,
        'deel_hr_custom_reports' as feature_name,
        'count_custom_reports_30d' as input_metric_1_name,
        'orgs_active' as input_metric_2_name,
        'count_custom_reports_30d' as output_metric_name,
        coalesce(iofd.metric_result, 0) as input_metric_1,
        1::integer as input_metric_2,
        input_metric_1 / input_metric_2 as output_metric,
        case
            when output_metric >= 1 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from active_contract_counts as acc
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                acc.date = iofd.reporting_date
                and acc.organization_id = iofd.organization_id
                and iofd.feature_name = 'deel_hr_custom_reports'
    where acc.total_contracts_active > 0
    group by all
),

hr__deel_hr_org_chart_relationships__cte1 as (

    select
        acc.date,
        acc.organization_id,
        'hr' as feature_category,
        'deel_hr_org_chart_relationships' as feature_name,
        'count_org_chart_uses_30d' as input_metric_1_name,
        'orgs_active' as input_metric_2_name,
        'count_org_chart_uses_30d' as output_metric_name,
        coalesce(iofd.metric_result, 0) as input_metric_1,
        1::integer as input_metric_2,
        input_metric_1 / input_metric_2 as output_metric,
        case
            when output_metric >= 1 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from active_contract_counts as acc
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                acc.date = iofd.reporting_date
                and acc.organization_id = iofd.organization_id
                and iofd.feature_name = 'deel_hr_org_chart_relationships'
    where acc.total_contracts_active > 0
    group by all
),

equity__equity_grants_cte1 as (
    select
        acc.date,
        acc.organization_id::string as organization_id,
        'equity' as feature_category,
        'equity_grants' as feature_name,
        coalesce(count(distinct ihpfd.hris_profile_id), 0) as count_hris_profiles_w_equity_grant,
        max(acc.hris_profiles_with_contract_active) as total_hris_profiles_with_contract_active
    from active_contract_counts as acc
        left join {{ ref('int_hris_profile_features_daily') }} as ihpfd
            on
                acc.date >= ihpfd.reporting_date
                and acc.organization_id = ihpfd.organization_id
                and ihpfd.feature_name = 'equity_grants'
                and ihpfd.metric_result > 0 -- Only HRIS Profiles with equities
    where
        acc.hris_profiles_with_contract_active > 0
    group by all
),

equity__equity_grants_cte2 as (
    select
        date,
        organization_id,
        feature_category,
        feature_name,
        'count_hris_profiles_w_equity_grant' as input_metric_1_name,
        'total_active_hris_profiles' as input_metric_2_name,
        'pct_active_hris_profiles_w_equity' as output_metric_name,
        count_hris_profiles_w_equity_grant as input_metric_1,
        total_hris_profiles_with_contract_active as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric != 0 and output_metric < .05 then 'early_adoption'
            when output_metric >= .05 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from equity__equity_grants_cte1
),

equity__eor_equity_service_cte1 as (
    select
        acc.date,
        acc.organization_id::string as organization_id,
        'equity' as feature_category,
        'eor_equity_service' as feature_name,
        count(distinct ihpfd.hris_profile_id) as count_hris_profiles_eor_equity_enabled,
        max(acc.hris_profiles_with_eor_contracts_active) as total_hris_profiles_w_eor_contracts
    from active_contract_counts as acc
        left join {{ ref('int_hris_profile_features_daily') }} as ihpfd
            on
                acc.date = ihpfd.reporting_date
                and acc.organization_id = ihpfd.organization_id
                and ihpfd.feature_name = 'eor_equity_service'
                and ihpfd.metric_result = 1 -- Only HRIS Profiles with that are enabled
    where
        acc.hris_profiles_with_eor_contracts_active > 0
    group by all
),

equity__eor_equity_service_cte2 as (
    select
        date,
        organization_id,
        feature_category,
        feature_name,
        'count_hris_profiles_eor_equity_enabled' as input_metric_1_name,
        'total_hris_profiles_w_eor_contracts' as input_metric_2_name,
        'pct_active_hris_profiles_eor_equity_enabled' as output_metric_name,
        count_hris_profiles_eor_equity_enabled as input_metric_1,
        total_hris_profiles_w_eor_contracts as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric != 0 and output_metric < .05 then 'early_adoption'
            when output_metric >= .05 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted

    from equity__eor_equity_service_cte1
),

ai__misclassification_assessments_cte as ( -- final calculation for AI Misclassification Assessments CTE
    select
        acc.date,
        acc.organization_id,
        'contracts' as feature_category,
        'misclassification_assessment' as feature_name,
        'count_hris_profiles_w_misclassification_assessment_365d' as input_metric_1_name,
        'hris_profiles_w_ic_contracts_active' as input_metric_2_name,
        'pct_hris_profiles_w_misclassification_assessment_365d' as output_metric_name,
        coalesce(count(distinct ihpfd.hris_profile_id), 0) as input_metric_1,
        max(acc.hris_profiles_with_ic_contracts_active) as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric != 0 and output_metric < .10 then 'early_adoption'
            when output_metric >= .10 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from active_contract_counts as acc
        left join {{ ref('int_hris_profile_features_daily') }} as ihpfd
            on
                ihpfd.reporting_date between acc.date - 365 and acc.date
                and acc.organization_id = ihpfd.organization_id
                and ihpfd.feature_name = 'misclassification_assessment'
                and ihpfd.metric_result > 0 -- Only HRIS Profiles with misclassification assessments
    where
        acc.hris_profiles_with_ic_contracts_active > 0
    group by all
),

fintech_ic_profiles_w_approved_advance_cte_1 as ( -- initial aggregation for deel advance Feature metrics
    select
        acc.date,
        acc.organization_id,
        'fintech' as feature_category,
        'deel_advance' as feature_name,
        'count_ic_profiles_w_ongoing_approved_advance' as input_metric_1_name,
        'count_ic_profiles_eligible_for_advance' as input_metric_2_name,
        'pct_ic_profiles_w_ongoing_approved_advance' as output_metric_name,
        count(distinct ipfd.profile_id) as input_metric_1,
        cag.contractors_eligible_for_deel_advance as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric != 0 and output_metric < .2 then 'early_adoption'
            when output_metric >= .2 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from active_contract_counts as acc
        left join contracts_additional_aggregates as cag on acc.date = cag.date and acc.organization_id = cag.organization_id
        left join {{ ref('int_profile_features_daily') }} as ipfd
            on
                acc.organization_id = ipfd.organization_id
                and acc.date = ipfd.date
                and feature_name = 'deel_advance'
    where cag.contractors_eligible_for_deel_advance > 0
    group by all
),

fintech__client_late_payment_fee__cte1 as (
    select
        acc.date,
        acc.organization_id::string as organization_id,
        'fintech' as feature_category,
        'client_late_payment_fee' as feature_name,
        'orgs_w_paid_late_payment_fee' as input_metric_1_name,
        'orgs_active' as input_metric_2_name,
        'cnt_orgs_w_paid_late_payment_fee' as output_metric_name_1,
        iff(iofd.metric_result > 0, 1, 0) as input_metric_1,
        1::integer as input_metric_2,
        input_metric_1 / input_metric_2 as output_metric,
        case
            when input_metric_1 = 1 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from active_contract_counts as acc
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                acc.organization_id = iofd.organization_id
                and iofd.feature_name = 'client_late_payment_fee'
    where acc.total_contracts_active > 0
    -- duplicates on the org & date join. Qualify removes the incomplete null join records and leaves us with the records we desire in int_organization_features_daily.sql
    qualify
        row_number() over (partition by acc.date, acc.organization_id order by iofd.metric_result desc nulls last) = 1
),

fintech__client_balances__cte1 as (
    select
        acc.date,
        acc.organization_id::string as organization_id,
        'fintech' as feature_category,
        'client_balances' as feature_name,
        'orgs_w_client_balances' as input_metric_1_name,
        'orgs_active' as input_metric_2_name,
        'cnt_orgs_w_client_balance' as output_metric_name_1,
        iff(iofd.metric_result > 0, 1, 0) as input_metric_1,
        1::integer as input_metric_2,
        round(input_metric_1 / input_metric_2, 2) as output_metric,
        case
            when input_metric_1 = 1 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from active_contract_counts as acc
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                acc.organization_id = iofd.organization_id
                and iofd.feature_name = 'client_w_client_balances'
                and acc.date = iofd.reporting_date
    where acc.total_contracts_active > 0
),

on__background_checks_cte1 as (
    select *
    from {{ ref('int_organization_features_daily') }}
    where
        feature_name = 'background_checks'
        or contains(feature_name, 'bgc_')
),

on__background_checks_cte2 as (
    select
        acc.date,
        acc.organization_id::string as organization_id,
        'onboarding' as feature_category,
        iofd.feature_name,
        iofd.metric_name as input_metric_1_name,
        null as input_metric_2_name,
        iofd.metric_name as output_metric_name_1,
        iofd.metric_result as input_metric_1,
        null as input_metric_2,
        input_metric_1 as output_metric,
        case
            when input_metric_1 > 0 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from active_contract_counts as acc
        left join on__background_checks_cte1 as iofd
            on
                acc.organization_id = iofd.organization_id
                and acc.date = iofd.reporting_date
    where acc.total_contracts_active > 0
),

fintech__gp_expenses_cte_1 as ( -- initial aggregation for EOR Expense Feature metrics
    select
        acc.date,
        acc.organization_id,
        'fintech' as feature_category,
        'gp_expenses' as feature_name,
        count(distinct case
            when
                b_icfd.feature_name = 'gp_expenses'
                and b_icfd.first_usage_date <= acc.date
                and (b_icfd.last_usage_date >= dateadd(day, -89, acc.date) or b_icfd.last_usage_date is null)
                then b_icfd.contract_id
        end) as gp_contracts_w_expenses_90r,
        max(acc.gp_contracts_active) as gp_contracts_active
    from
        active_contract_counts as acc
        left join {{ ref('int_contract_features_daily') }} as a_icfd
            on
                acc.date = a_icfd.date
                and acc.organization_id = a_icfd.organization_id
        left join --noqa
            (--noqa
                select
                    organization_id,
                    contract_id,
                    feature_name,
                    min(date) as first_usage_date,
                    max(date) as last_usage_date
                from {{ ref('int_contract_features_daily') }}
                where feature_name = 'gp_expenses'
                group by all
            ) as b_icfd --noqa
            on
                acc.organization_id = b_icfd.organization_id
                and acc.date >= b_icfd.first_usage_date
    where acc.gp_contracts_active > 0
    group by all
),

fintech__gp_expenses_cte_2 as ( -- final calculation for GP Expense Feature metrics
    select
        date,
        organization_id,
        feature_category,
        feature_name,
        'gp_contracts_w_expenses_last_90_days' as input_metric_1_name,
        'gp_contracts_active' as input_metric_2_name,
        'pct_active_gp_contracts_w_expenses' as output_metric_name,
        gp_contracts_w_expenses_90r as input_metric_1,
        gp_contracts_active as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric != 0 and output_metric < .30 then 'early_adoption'
            when output_metric >= .30 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted

    from fintech__gp_expenses_cte_1
),

fintech_ic_profiles_w_approved_pos_tx_transaction_cte_1 as (
    select
        acc.date,
        acc.organization_id,
        'fintech' as feature_category,
        'deel_card' as feature_name,
        'count_ic_profiles_w_approved_pos_tx_transaction' as input_metric_1_name,
        'ic_contracts_active' as input_metric_2_name,
        'pct_ic_profiles_w_approved_pos_tx_transaction' as output_metric_name,
        count(distinct ipfd.profile_id) as input_metric_1,
        acc.ic_contracts_active as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric != 0 and output_metric < .2 then 'early_adoption'
            when output_metric >= .2 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from active_contract_counts as acc
        left join {{ ref('int_profile_features_daily') }} as ipfd
            on
                acc.organization_id = ipfd.organization_id
                and acc.date = ipfd.date
                and ipfd.feature_name = 'deel_card'
    where acc.ic_contracts_active > 0
    group by all
),

fintech_ic_profiles_used_early_withdrawal as (
    select
        acc.date,
        acc.organization_id,
        'fintech' as feature_category,
        'early_withdrawals' as feature_name,
        'count_ic_profiles_used_early_withdrawal' as input_metric_1_name,
        'ic_contracts_active' as input_metric_2_name,
        'pct_count_ic_profiles_used_early_withdrawal' as output_metric_name,
        count(distinct ipfd.profile_id) as input_metric_1,
        acc.ic_contracts_active as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric != 0 and output_metric < .2 then 'early_adoption'
            when output_metric >= .2 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from active_contract_counts as acc
        left join {{ ref('int_profile_features_daily') }} as ipfd
            on
                acc.organization_id = ipfd.organization_id
                and acc.date = ipfd.date
                and ipfd.feature_name = 'early_withdrawals'
    where acc.ic_contracts_active > 0
    group by all
),

fintech__orgs_w_push_payment_method__cte1 as (
    select
        acc.date,
        acc.organization_id::string as organization_id,
        'fintech' as feature_category,
        'client_w_push_payment_method' as feature_name,
        'cnt_client_push_payment_org' as input_metric_1_name,
        'orgs_active' as input_metric_2_name,
        'pct_orgs_w_push_payment_method' as output_metric_name_1,
        coalesce(iofd.metric_result, 0) as input_metric_1,
        1::integer as input_metric_2,
        input_metric_1 / input_metric_2 as output_metric,
        case
            when input_metric_1 = 1 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from active_contract_counts as acc
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                acc.date = iofd.reporting_date
                and acc.organization_id = iofd.organization_id
                and iofd.feature_name = 'client_w_push_payment_method'
    where acc.total_contracts_active > 0
    group by all
),

fintech__orgs_w_pull_payment_method__cte1 as (
    select
        acc.date,
        acc.organization_id::string as organization_id,
        'fintech' as feature_category,
        'client_w_pull_payment_method' as feature_name,
        'cnt_client_pull_payment_org' as input_metric_1_name,
        'orgs_active' as input_metric_2_name,
        'pct_orgs_w_pull_payment_method' as output_metric_name_1,
        coalesce(iofd.metric_result, 0) as input_metric_1,
        1::integer as input_metric_2,
        input_metric_1 / input_metric_2 as output_metric,
        case
            when input_metric_1 = 1 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from active_contract_counts as acc
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                acc.date = iofd.reporting_date
                and acc.organization_id = iofd.organization_id
                and iofd.feature_name = 'client_w_pull_payment_method'
    where acc.total_contracts_active > 0
    group by all
),

contractors__mass_line_item_uploads__cte1 as (
    select
        acc.date,
        acc.organization_id::string as organization_id,
        'contracts' as feature_category,
        'mass_line_item_uploads' as feature_name,
        'count_orgs_w_mass_line_item_uploads_30d' as input_metric_1_name,
        'count_orgs_w_active_ic_contracts' as input_metric_2_name,
        'pct_ic_orgs_with_mass_line_item_uploads_30_days' as output_metric_name,
        coalesce(iofd.metric_result, 0) as input_metric_1,
        1::integer as input_metric_2,
        input_metric_1 / input_metric_2 as output_metric,
        case
            when iofd.metric_result is not null then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(iofd.metric_result = 1, false) as is_adopted
    from active_contract_counts as acc
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                acc.date = iofd.reporting_date
                and acc.organization_id = iofd.organization_id
                and iofd.feature_name = 'mass_line_item_uploads'
    where acc.ic_contracts_active > 0
    qualify
        row_number() over (partition by acc.date, acc.organization_id order by iofd.metric_result desc nulls last) = 1
),

hr__deel_hr_setup__cte1 as (
    select
        acc.date,
        acc.organization_id::string as organization_id,
        'hr' as feature_category,
        'deel_hr_setup' as feature_name,
        'count_orgs_w_deel_hr_setup_date' as input_metric_1_name,
        'orgs_active' as input_metric_2_name,
        'pct_orgs_w_deel_hr_setup_date' as output_metric_name_1,
        coalesce(iofd.metric_result, 0) as input_metric_1,
        1::integer as input_metric_2,
        input_metric_1 / input_metric_2 as output_metric,
        case
            when input_metric_1 = 1 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from active_contract_counts as acc
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                acc.organization_id = iofd.organization_id
                and acc.date = iofd.reporting_date
                and iofd.feature_name = 'deel_hr_setup'
    where acc.total_contracts_active > 0
    group by all
),

hr__deel_hr_custom_fields__cte1 as (
    select
        acc.date,
        acc.organization_id::string as organization_id,
        'hr' as feature_category,
        'deel_hr_custom_fields' as feature_name,
        'count_workers_using_custom_fields_w_value' as input_metric_1_name,
        'total_hris_profiles_with_contract_active' as input_metric_2_name,
        'pct_workers_using_custom_fields_w_value' as output_metric_name_1,
        coalesce(count(distinct ihpfd.hris_profile_id), 0) as input_metric_1,
        max(acc.hris_profiles_with_contract_active) as input_metric_2,
        input_metric_1 / input_metric_2 as output_metric,
        case
            when output_metric != 0 and output_metric < .10 then 'early_adoption'
            when output_metric >= .10 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from active_contract_counts as acc
        left join {{ ref('int_hris_profile_features_daily') }} as ihpfd
            on
                acc.organization_id = ihpfd.organization_id
                and acc.date = ihpfd.reporting_date
                and ihpfd.feature_name = 'deel_hr_custom_fields'
                and ihpfd.metric_result = 1
    where acc.hris_profiles_with_contract_active > 0
    group by all
),

hr__profiles_w_documents_engagement_cte1 as (
    select
        acc.date,
        acc.organization_id,
        'hr' as feature_category,
        'documents_engagement' as feature_name,
        'count_profiles_w_documents_engagements_last_180d' as input_metric_1_name,
        'profiles_active' as input_metric_2_name,
        'pct_profiles_w_documents_engagements_last_180d' as output_metric_name,
        count(distinct ipfd.profile_id) as input_metric_1,
        acc.profiles_with_contract_active as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric != 0 and output_metric < .02 then 'early_adoption'
            when output_metric >= .02 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from active_contract_counts as acc
        left join {{ ref('int_profile_features_daily') }} as ipfd
            on
                acc.organization_id = ipfd.organization_id
                and acc.date = ipfd.date
                and ipfd.feature_name = 'documents_engagement'
    where acc.total_contracts_active > 0
    group by all
),

peo__peo_autopayroll_cte1 as (
    select
        acc.date,
        acc.organization_id,
        'peo' as feature_category,
        'peo_autopayroll' as feature_name,
        'is_peo_autopayroll_activated' as input_metric_1_name,
        'orgs_with_peo_active' as input_metric_2_name,
        'is_peo_autopayroll_activated' as output_metric_name,
        iff(iofd.metric_result > 0, 1, 0) as input_metric_1,
        1::integer as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric > 0 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from active_contract_counts as acc
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                acc.organization_id = iofd.organization_id
                and acc.date = iofd.reporting_date
                and iofd.feature_name = 'peo_autopayroll'
    where acc.peo_contracts_active > 0
    group by all
),

platform__roles_cte1 as (
    select
        acc.date,
        acc.organization_id,
        'platform' as feature_category,
        'roles' as feature_name,
        'count_profiles_w_non_admin_roles_assigned' as input_metric_1_name,
        'profiles_active' as input_metric_2_name,
        'pct_profiles_w_non_admin_roles_assigned' as output_metric_name,
        count(distinct ipfd.profile_id) as input_metric_1,
        acc.profiles_with_contract_active as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when input_metric_1 != 0 and input_metric_1 < 2 then 'early_adoption'
            when input_metric_1 >= 2 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from active_contract_counts as acc
        left join {{ ref('int_profile_features_daily') }} as ipfd
            on
                acc.organization_id = ipfd.organization_id
                and acc.date = ipfd.date
                and ipfd.feature_name = 'roles'
    where acc.total_contracts_active > 0
    group by all
),

temp_hr__deel_hr_time_off_usage__cte1 as ( -- final calculation for Deel HR Time Off metrics
    select
        org.reporting_date as date,
        org.organization_id,
        'temp_hr_habit_calculation' as feature_category,
        'temp_deel_hr_time_off_usage' as feature_name,
        'count_time_off_uses' as input_metric_1_name,
        'orgs_active' as input_metric_2_name,
        'count_time_off_uses' as output_metric_name,
        coalesce(iofd.metric_result, 0) as input_metric_1,
        1::integer as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric >= 1 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from daily_organization_spine as org
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                org.reporting_date = iofd.reporting_date
                and org.organization_id = iofd.organization_id
                and iofd.feature_name = 'temp_deel_hr_time_off_usage'

    group by all
),

temp_hr__deel_hr_mass_editing__cte1 as ( -- final calculation for Deel HR Mass Editing metrics
    select
        org.reporting_date as date,
        org.organization_id,
        'temp_hr_habit_calculation' as feature_category,
        'temp_deel_hr_mass_editing' as feature_name,
        'count_mass_edits' as input_metric_1_name,
        'orgs_active' as input_metric_2_name,
        'count_mass_edits' as output_metric_name,
        coalesce(iofd.metric_result, 0) as input_metric_1,
        1::integer as input_metric_2,
        input_metric_1 / input_metric_2 as output_metric,
        case
            when output_metric >= 1 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from daily_organization_spine as org
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                org.reporting_date = iofd.reporting_date
                and org.organization_id = iofd.organization_id
                and iofd.feature_name = 'temp_deel_hr_mass_editing'

    group by all
),

temp_hr__deel_hr_workflows_engagement__cte1 as ( -- final calculation for Deel HR Workflow metrics
    select
        org.reporting_date as date,
        org.organization_id,
        'temp_hr_habit_calculation' as feature_category,
        'temp_deel_hr_workflows_engagement' as feature_name,
        'count_workflows' as input_metric_1_name,
        'orgs_active' as input_metric_2_name,
        'count_workflows' as output_metric_name,
        coalesce(iofd.metric_result, 0) as input_metric_1,
        1::integer as input_metric_2,
        input_metric_1 / input_metric_2 as output_metric,
        case
            when output_metric >= 1 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from daily_organization_spine as org
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                org.reporting_date = iofd.reporting_date
                and org.organization_id = iofd.organization_id
                and iofd.feature_name = 'temp_deel_hr_workflows_engagement'

    group by all
),

temp_hr__deel_hr_direct_employee_onboarding__cte1 as ( -- final calculation for Deel Direct Employee Onboarding metrics
    select
        org.reporting_date as date,
        org.organization_id,
        'temp_hr_habit_calculation' as feature_category,
        'temp_deel_hr_direct_employee_onboarding' as feature_name,
        'count_direct_employees_onboarded' as input_metric_1_name,
        'orgs_active' as input_metric_2_name,
        'count_direct_employees_onboarded' as output_metric_name,
        coalesce(iofd.metric_result, 0) as input_metric_1,
        1::integer as input_metric_2,
        input_metric_1 / input_metric_2 as output_metric,
        case
            when output_metric >= 1 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from daily_organization_spine as org
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                org.reporting_date = iofd.reporting_date
                and org.organization_id = iofd.organization_id
                and iofd.feature_name = 'temp_deel_hr_direct_employee_onboarding'

    group by all
),

temp_hr__deel_hr_direct_employee_offboarding__cte1 as ( -- final calculation for Deel Direct Employee Offboarding metrics
    select
        org.reporting_date as date,
        org.organization_id,
        'temp_hr_habit_calculation' as feature_category,
        'temp_deel_hr_direct_employee_offboarding' as feature_name,
        'count_direct_employees_offboarded' as input_metric_1_name,
        'orgs_active' as input_metric_2_name,
        'count_direct_employees_offboarded' as output_metric_name,
        coalesce(iofd.metric_result, 0) as input_metric_1,
        1::integer as input_metric_2,
        input_metric_1 / input_metric_2 as output_metric,
        case
            when output_metric >= 1 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from daily_organization_spine as org
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                org.reporting_date = iofd.reporting_date
                and org.organization_id = iofd.organization_id
                and iofd.feature_name = 'temp_deel_hr_direct_employee_offboarding'

    group by all
),

temp_hr__deel_hr_direct_employee_logins__cte1 as ( -- final calculation for Deel Direct Employee Logins metrics
    select
        org.reporting_date as date,
        org.organization_id,
        'temp_hr_habit_calculation' as feature_category,
        'temp_deel_hr_direct_employee_logins' as feature_name,
        'count_direct_employee_logins' as input_metric_1_name,
        'orgs_active' as input_metric_2_name,
        'count_direct_employee_logins' as output_metric_name,
        coalesce(iofd.metric_result, 0) as input_metric_1,
        1::integer as input_metric_2,
        input_metric_1 / input_metric_2 as output_metric,
        case
            when output_metric >= 1 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from daily_organization_spine as org
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                org.reporting_date = iofd.reporting_date
                and org.organization_id = iofd.organization_id
                and iofd.feature_name = 'temp_deel_hr_direct_employee_logins'

    group by all
),

temp_hr__deel_hr_dashboards__cte1 as ( -- final calculation for Deel Direct Employee Onboarding metrics
    select
        org.reporting_date as date,
        org.organization_id,
        'temp_hr_habit_calculation' as feature_category,
        'temp_deel_hr_dashboards' as feature_name,
        'count_dashboard_usage' as input_metric_1_name,
        'orgs_active' as input_metric_2_name,
        'count_dashboard_usage' as output_metric_name,
        coalesce(iofd.metric_result, 0) as input_metric_1,
        1::integer as input_metric_2,
        input_metric_1 / input_metric_2 as output_metric,
        case
            when output_metric >= 1 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from daily_organization_spine as org
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                org.reporting_date = iofd.reporting_date
                and org.organization_id = iofd.organization_id
                and iofd.feature_name = 'temp_deel_hr_dashboards'

    group by all
),

temp_hr__deel_hr_custom_reports__cte1 as (

    select
        org.reporting_date as date,
        org.organization_id,
        'temp_hr_habit_calculation' as feature_category,
        'temp_deel_hr_custom_reports' as feature_name,
        'count_custom_reports' as input_metric_1_name,
        'orgs_active' as input_metric_2_name,
        'count_custom_reports' as output_metric_name,
        coalesce(iofd.metric_result, 0) as input_metric_1,
        1::integer as input_metric_2,
        input_metric_1 / input_metric_2 as output_metric,
        case
            when output_metric >= 1 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from daily_organization_spine as org
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                org.reporting_date = iofd.reporting_date
                and org.organization_id = iofd.organization_id
                and iofd.feature_name = 'temp_deel_hr_custom_reports'

    group by all
),

temp_hr__deel_hr_org_chart_relationships__cte1 as (

    select
        org.reporting_date as date,
        org.organization_id,
        'temp_hr_habit_calculation' as feature_category,
        'temp_deel_hr_org_chart_relationships' as feature_name,
        'count_org_chart_uses' as input_metric_1_name,
        'orgs_active' as input_metric_2_name,
        'count_org_chart_uses' as output_metric_name,
        coalesce(iofd.metric_result, 0) as input_metric_1,
        1::integer as input_metric_2,
        input_metric_1 / input_metric_2 as output_metric,
        case
            when output_metric >= 1 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from daily_organization_spine as org
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                org.reporting_date = iofd.reporting_date
                and org.organization_id = iofd.organization_id
                and iofd.feature_name = 'temp_deel_hr_org_chart_relationships'

    group by all
),

temp_hr__deel_hr_count_custom_fields_usage__cte_1 as (

    select
        org.reporting_date as date,
        org.organization_id,
        'temp_hr_habit_calculation' as feature_category,
        'temp_deel_hr_custom_fields_usage' as feature_name,
        'count_custom_fields_used' as input_metric_1_name,
        'orgs_active' as input_metric_2_name,
        'count_custom_fields_used' as output_metric_name,
        coalesce(iofd.metric_result, 0) as input_metric_1,
        1::integer as input_metric_2,
        input_metric_1 / input_metric_2 as output_metric,
        case
            when output_metric >= 1 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from daily_organization_spine as org
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                org.reporting_date = iofd.reporting_date
                and org.organization_id = iofd.organization_id
                and iofd.feature_name = 'temp_deel_hr_custom_fields_usage'

    group by all
),

hr__deel_hr_org_structure_usage__cte1 as (
    select
        acc.date,
        acc.organization_id,
        'hr' as feature_category,
        'deel_hr_org_structure_usage' as feature_name,
        'count_org_structure_uses_30d' as input_metric_1_name,
        'orgs_active' as input_metric_2_name,
        'count_org_structure_uses_30d' as output_metric_name,
        iff(iofd.metric_result > 0, 1, 0) as input_metric_1,
        1::integer as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric > 0 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from active_contract_counts as acc
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                acc.organization_id = iofd.organization_id
                and acc.date = iofd.reporting_date
                and iofd.feature_name = 'deel_hr_org_structure_usage'
    where acc.total_contracts_active > 0
    group by all
),

hr__deel_hr_org_chart_usage__cte1 as (
    select
        acc.date,
        acc.organization_id,
        'hr' as feature_category,
        'deel_hr_org_chart_usage' as feature_name,
        'count_org_chart_key_actions_30d' as input_metric_1_name,
        'orgs_active' as input_metric_2_name,
        'count_org_chart_key_actions_30d' as output_metric_name,
        iff(iofd.metric_result > 0, 1, 0) as input_metric_1,
        1::integer as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric > 0 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from active_contract_counts as acc
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                acc.organization_id = iofd.organization_id
                and acc.date = iofd.reporting_date
                and iofd.feature_name = 'deel_hr_org_chart_usage'
    where acc.total_contracts_active > 0
    group by all
),

hr__deel_hr_org_structure_adoption__cte1 as (
    select
        acc.date,
        acc.organization_id::string as organization_id,
        'hr' as feature_category,
        'deel_hr_org_structure_adoption' as feature_name,
        'count_workers_w_org_structure_or_relation_assigned' as input_metric_1_name,
        'total_hris_profiles_with_contract_active' as input_metric_2_name,
        'pct_workers_w_org_structure_or_relation_assigned' as output_metric_name_1,
        coalesce(count(distinct ihpfd.hris_profile_id), 0) as input_metric_1,
        max(acc.hris_profiles_with_contract_active) as input_metric_2,
        input_metric_1 / input_metric_2 as output_metric,
        case
            when output_metric >= .10 and output_metric < .50 then 'early_adoption'
            when output_metric >= .50 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from active_contract_counts as acc
        left join {{ ref('int_hris_profile_features_daily') }} as ihpfd
            on
                acc.organization_id = ihpfd.organization_id
                and acc.date = ihpfd.reporting_date
                and ihpfd.feature_name = 'deel_hr_org_structure_adoption'
                and ihpfd.metric_result > 0
    where
        acc.hris_profiles_with_contract_active > 0
    group by all
),

hr__deel_hr_features_discovery__cte1 as (
    select
        acc.date,
        acc.organization_id,
        'hr' as feature_category,
        'deel_hr_features_discovery' as feature_name,
        'count_discovery_steps_completed' as input_metric_1_name,
        'orgs_with_activation_list_enabled' as input_metric_2_name,
        'count_discovery_steps_completed' as output_metric_name,
        coalesce(iofd.metric_result, 0) as input_metric_1,
        1::integer as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric >= 4 then 'adopted'
            when output_metric > 0 then 'early_adoption'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from active_contract_counts as acc
        inner join {{ ref('int_organization_features_daily') }} as iofd
            on
                acc.organization_id = iofd.organization_id
                and acc.date = iofd.reporting_date
                and iofd.feature_name = 'deel_hr_features_discovery'
    where
        acc.total_contracts_active > 0
    group by all
),

hr__deel_hr_org_chart_adoption__cte1 as (
    select
        acc.date,
        acc.organization_id::string as organization_id,
        'hr' as feature_category,
        'deel_hr_org_chart_adoption' as feature_name,
        'count_workers_w_org_chart_key_actions_30d' as input_metric_1_name,
        'total_hris_profiles_with_contract_active' as input_metric_2_name,
        'pct_workers_w_org_chart_key_actions_30d' as output_metric_name_1,
        coalesce(count(distinct ihpfd.hris_profile_id), 0) as input_metric_1,
        max(acc.hris_profiles_with_contract_active) as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric != 0 and output_metric < .10 then 'early_adoption'
            when output_metric >= .10 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from active_contract_counts as acc
        left join {{ ref('int_hris_profile_features_daily') }} as ihpfd
            on
                acc.organization_id = ihpfd.organization_id
                and acc.date = ihpfd.reporting_date
                and ihpfd.feature_name = 'deel_hr_org_chart_adoption'
                and ihpfd.metric_result > 0
    where
        acc.hris_profiles_with_contract_active > 0
    group by all
),

hr__deel_hr_time_tracking_usage__cte1 as (
    select
        acc.date,
        acc.organization_id,
        'hr' as feature_category,
        'deel_hr_time_tracking' as feature_name,
        'count_time_tracking_shifts_submitted_30d' as input_metric_1_name,
        'orgs_active' as input_metric_2_name,
        'count_time_tracking_shifts_submitted_30d' as output_metric_name,
        coalesce(iofd.metric_result, 0) as input_metric_1,
        1::integer as input_metric_2,
        round(input_metric_1 / nullif(input_metric_2, 0), 2) as output_metric,
        case
            when output_metric > 0 then 'adopted'
            else 'no_adoption'
        end as adoption_status,
        coalesce(adoption_status = 'adopted', false) as is_adopted
    from active_contract_counts as acc
        left join {{ ref('int_organization_features_daily') }} as iofd
            on
                acc.organization_id = iofd.organization_id
                and acc.date = iofd.reporting_date
                and iofd.feature_name = 'deel_hr_time_tracking'
    where acc.total_contracts_active > 0
    group by all
),

feature_metric_union as (

    select *
    from total_contracts_cte

    union all

    select *
    from eor__eor_contracts_cte1

    union all

    select *
    from eor__eor_hourly_contracts_cte1

    union all

    select *
    from eor__eor_mobility_contracts_cte1

    union all

    select *
    from gp__gp_contracts_cte1

    union all

    select *
    from ic__ic_contracts_cte1

    union all

    select *
    from ic__ic_shielded_contracts_cte1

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
    from eor__eor_early_invoicing__cte

    union all

    select *
    from eor__eor_onboarding_job_templates__cte

    union all

    select *
    from eor__eor_termination_documents_signed_in_platform_client__cte

    union all

    select *
    from eor__eor_termination_documents_signed_in_platform_employee__cte

    union all

    select *
    from eor__eor_cost_calculator__cte1

    union all

    select *
    from eor__eor_onboarding_quote_automation__cte

    union all

    select *
    from eor__eor_expenses_cte_2

    union all

    select *
    from eor__eor_benefits_cte2

    union all

    select *
    from eor__eor_custom_employee_agreements__cte1

    union all

    select *
    from eor__eor_onboarding_ai_passport_validation__cte1

    union all

    select *
    from eor__eor_time_off_request__cte1

    union all

    select *
    from eor__eor_own_entity_calculator__cte1

    union all

    select *
    from eor__eor_offboarding_cost_calculator__cte1

    union all

    select *
    from eor__eor_bulk_cost_calculator__cte1

    union all

    select *
    from deel_ai__conversations__cte1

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
    from fintech__client_late_payment_fee__cte1

    union all

    select *
    from fintech__client_balances__cte1

    union all

    select *
    from fintech_ic_profiles_w_approved_advance_cte_1

    union all

    select *
    from fintech__gp_expenses_cte_2

    union all

    select *
    from integrations__integration_categories__count_active_orgs__cte1

    union all
    select *
    from api__api_requests__cte1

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
    from contracts__contracts_wework_cte2

    union all

    select *
    from equity__equity_grants_cte2

    union all

    select *
    from equity__eor_equity_service_cte2

    union all

    select *
    from hr__deel_hr_time_off__cte1

    union all

    select *
    from hr__deel_hr_time_off_usage__cte1

    union all

    select *
    from hr__deel_hr_mass_editing__cte1

    union all

    select *
    from hr__deel_hr_workflows_engagement__cte1

    union all

    select *
    from hr__deel_hr_workflows_adoption__cte1

    union all

    select *
    from hr__deel_hr_direct_employee_onboarding__cte1

    union all

    select *
    from hr__deel_hr_direct_employee_offboarding__cte1

    union all

    select *
    from hr__deel_hr_direct_employee_logins__cte1

    union all

    select *
    from fintech_ic_profiles_w_approved_pos_tx_transaction_cte_1

    union all

    select *
    from hr__deel_hr_custom_reports__cte1

    union all

    select *
    from hr__deel_hr_dashboards__cte1

    union all

    select *
    from hr__deel_hr_org_chart_relationships__cte1

    union all

    select *
    from ai__misclassification_assessments_cte

    union all

    select *
    from on__background_checks_cte2

    union all

    select *
    from fintech__orgs_w_push_payment_method__cte1

    union all

    select *
    from fintech__orgs_w_pull_payment_method__cte1

    union all

    select *
    from fintech_ic_profiles_used_early_withdrawal

    union all

    select *
    from contractors__mass_line_item_uploads__cte1

    union all

    select *
    from hr__deel_hr_setup__cte1

    union all

    select *
    from hr__deel_hr_custom_fields__cte1

    union all

    select *
    from hr__profiles_w_documents_engagement_cte1

    union all

    select *
    from peo__peo_autopayroll_cte1

    union all

    select *
    from eor__eor_benefits_healthcare_cte2

    union all

    select *
    from eor__eor_benefits_life_insurance_cte2

    union all

    select *
    from eor__eor_benefits_pension_cte2

    union all

    select *
    from eor__eor_benefits_meal_voucher_cte2

    union all

    select *
    from eor__eor_benefits_mental_health_cte2

    union all

    select *
    from platform__roles_cte1

    union all

    select *
    from fintech__automated_payments

    union all

    select *
    from contracts__contracts_ic_health_insurance_cte2

    union all

    select *
    from fintech__automated_billing

    union all

    select *
    from deel_engage__assignments__cte1

    union all

    select *
    from deel_engage__enabled__cte1

    union all

    select *
    from contracts__contracts_multiple_signatories_adoption_cte

    union all

    select *
    from contracts__contracts_multiple_signatories_enablement_cte

    union all

    select *
    from contracts__contracts_approval_policies_cte

    union all

    select *
    from contracts__contracts_invoicing_policies_cte

    union all

    select *
    from contracts__contracts_ai_sow_cte

    union all

    select *
    from temp_hr__deel_hr_time_off_usage__cte1

    union all

    select *
    from temp_hr__deel_hr_mass_editing__cte1

    union all

    select *
    from temp_hr__deel_hr_workflows_engagement__cte1

    union all

    select *
    from temp_hr__deel_hr_direct_employee_onboarding__cte1

    union all

    select *
    from temp_hr__deel_hr_direct_employee_offboarding__cte1

    union all

    select *
    from temp_hr__deel_hr_direct_employee_logins__cte1

    union all

    select *
    from temp_hr__deel_hr_dashboards__cte1

    union all

    select *
    from temp_hr__deel_hr_custom_reports__cte1

    union all

    select *
    from temp_hr__deel_hr_org_chart_relationships__cte1

    union all

    select *
    from temp_hr__deel_hr_count_custom_fields_usage__cte_1

    union all

    select *
    from hr__deel_hr_org_structure_adoption__cte1

    union all

    select *
    from hr__deel_hr_org_structure_usage__cte1

    union all

    select *
    from hr__deel_hr_org_chart_usage__cte1

    union all

    select *
    from hr__deel_hr_features_discovery__cte1

    union all

    select *
    from hr__deel_hr_org_chart_adoption__cte1

    union all

    select *
    from hr__deel_hr_time_tracking_usage__cte1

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
                spine.reporting_date = metrics.date
                and spine.organization_id = metrics.organization_id
    where metrics.feature_name is not null
)

select *
from final
