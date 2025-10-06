-- int_contract_features_daily.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['core', 'product_data_hub'],
    enabled = false,
  )
}}

-- ideal schema > unique_key | date | organization_id | contract_id | feature_category | feature_name | metric_name | metric_result
-- all metric_results represented as integers

with daily_contract_spine as ( -- import date / contract_id values for date spine
    select
        date::date as date,
        is_month_last_day_or_now,
        contract_id,
        organization_id,
        contract_type_main
    from {{ ref('int_contract_activity_daily') }}
),

eor_expenses__count_expenses as ( -- CTE for the count_expenses metric
    select
        ar.created_at::date as start_date,
        ar.created_at::date as end_date, -- measuring occurrence as instance in time
        iec.contract_id,
        'eor' as feature_category,
        'eor_expenses' as feature_name,
        'count_eor_contracts_w_expenses' as metric_name,
        1::integer as metric_result
    from {{ ref('int_eor_adjustment_requests') }} as ar
        left join {{ ref('int_eor_contracts') }} as iec
            on ar.eor_contract_id = iec.eor_contract_id
    where
        ar.payroll_report_column_system_name = 'EXPENSE'
    group by all
    having count(distinct ar.adjustment_request_id) > 0
),

eor_benefits__is_enrolled_in_benefits as ( -- CTE for the is_enrolled_in_benefits metric
    select
        greatest_ignore_nulls(min(b.start_at::date), min(snap.start_at::date)) as start_date,
        max(coalesce(b.end_at::date, b.ended_at, current_date)) as end_date, -- b.ended_at refers to opt-out date. Naming to be re-factored
        b.contract_id,
        'eor' as feature_category,
        'eor_benefits' as feature_name,
        'is_enrolled_in_benefits' as metric_name,
        1::integer as metric_result
    from {{ ref('int_ba_benefits') }} as b
        inner join ( -- Check if the benefit has ever had status = 'ENROLLED'
            select
                contract_id,
                min(greatest_ignore_nulls(effective_from, dbt_valid_from)) as start_at
            from {{ ref('deel_public__ba_contract_benefits_snapshot') }}
            where
                _fivetran_deleted = false
                and (asserted_to > current_timestamp or asserted_to is null)
                and status = 'ENROLLED'
            group by 1
        ) as snap
            on b.contract_id = snap.contract_id
    where b.contract_type = 'EOR' -- this metric is only for EOR benefits
    group by all
),

eor_benefits__is_enrolled_in_benefit_healthcare as ( -- CTE for the is_enrolled_in_benefit_healthcare metric
    select
        greatest_ignore_nulls(min(b.start_at::date), min(snap_grouped.start_at::date)) as start_date,
        max(coalesce(b.end_at::date, b.ended_at, current_date)) as end_date, -- b.ended_at refers to opt-out date. Naming to be re-factored
        b.contract_id,
        'eor' as feature_category,
        'eor_benefits_healthcare' as feature_name,
        'is_enrolled_in_benefits' as metric_name,
        1::integer as metric_result
    from {{ ref('int_ba_benefits') }} as b
        inner join (
            select
                snap.contract_id,
                min(greatest_ignore_nulls(snap.effective_from, snap.dbt_valid_from)) as start_at
            from {{ ref('deel_public__ba_contract_benefits_snapshot') }} as snap
                inner join (
                    select distinct id
                    from {{ ref('deel_public__ba_contract_benefits_snapshot') }}
                    where
                        benefit_id = 1 -- Healthcare. This field was only available starting May 2024
                        and _fivetran_deleted = false
                        and (asserted_to > current_timestamp or asserted_to is null)
                ) as type_filter
                    on snap.id = type_filter.id
            where
                snap._fivetran_deleted = false
                and (snap.asserted_to > current_timestamp or snap.asserted_to is null)
                and snap.status = 'ENROLLED'
            group by 1
        ) as snap_grouped
            on b.contract_id = snap_grouped.contract_id
    where
        b.contract_type = 'EOR' -- this metric is only for EOR benefits
        and b.benefit_type = 'HEALTHCARE'
    group by all
),

eor_benefits__is_enrolled_in_benefit_life_insurance as ( -- CTE for the is_enrolled_in_benefit_life_insurance metric
    select
        greatest_ignore_nulls(min(b.start_at::date), min(snap_grouped.start_at::date)) as start_date,
        max(coalesce(b.end_at::date, b.ended_at, current_date)) as end_date, -- b.ended_at refers to opt-out date. Naming to be re-factored
        b.contract_id,
        'eor' as feature_category,
        'eor_benefits_life_insurance' as feature_name,
        'is_enrolled_in_benefits' as metric_name,
        1::integer as metric_result
    from {{ ref('int_ba_benefits') }} as b
        inner join (
            select
                snap.contract_id,
                min(greatest_ignore_nulls(snap.effective_from, snap.dbt_valid_from)) as start_at
            from {{ ref('deel_public__ba_contract_benefits_snapshot') }} as snap
                inner join (
                    select distinct id
                    from {{ ref('deel_public__ba_contract_benefits_snapshot') }}
                    where
                        benefit_id = 35 -- Life Insurance. This field was only available starting May 2024
                        and _fivetran_deleted = false
                        and (asserted_to > current_timestamp or asserted_to is null)
                ) as type_filter
                    on snap.id = type_filter.id
            where
                snap._fivetran_deleted = false
                and (snap.asserted_to > current_timestamp or snap.asserted_to is null)
                and snap.status = 'ENROLLED'
            group by 1
        ) as snap_grouped
            on b.contract_id = snap_grouped.contract_id
    where
        b.contract_type = 'EOR' -- this metric is only for EOR benefits
        and b.benefit_type = 'LIFE_INSURANCE'
    group by all
),

eor_benefits__is_enrolled_in_benefit_pension as ( -- CTE for the is_enrolled_in_benefit_pension metric
    select
        greatest_ignore_nulls(min(b.start_at::date), min(snap_grouped.start_at::date)) as start_date,
        max(coalesce(b.end_at::date, b.ended_at, current_date)) as end_date, -- b.ended_at refers to opt-out date. Naming to be re-factored
        b.contract_id,
        'eor' as feature_category,
        'eor_benefits_pension' as feature_name,
        'is_enrolled_in_benefits' as metric_name,
        1::integer as metric_result
    from {{ ref('int_ba_benefits') }} as b
        inner join (
            select
                snap.contract_id,
                min(greatest_ignore_nulls(snap.effective_from, snap.dbt_valid_from)) as start_at
            from {{ ref('deel_public__ba_contract_benefits_snapshot') }} as snap
                inner join (
                    select distinct id
                    from {{ ref('deel_public__ba_contract_benefits_snapshot') }}
                    where
                        benefit_id = 2 -- Pension. This field was only available starting May 2024
                        and _fivetran_deleted = false
                        and (asserted_to > current_timestamp or asserted_to is null)
                ) as type_filter
                    on snap.id = type_filter.id
            where
                snap._fivetran_deleted = false
                and (snap.asserted_to > current_timestamp or snap.asserted_to is null)
                and snap.status = 'ENROLLED'
            group by 1
        ) as snap_grouped
            on b.contract_id = snap_grouped.contract_id
    where
        b.contract_type = 'EOR' -- this metric is only for EOR benefits
        and b.benefit_type = 'PENSION'
    group by all
),

eor_benefits__is_enrolled_in_benefit_meal_voucher as ( -- CTE for the is_enrolled_in_benefit_meal_voucher metric
    select
        greatest_ignore_nulls(min(b.start_at::date), min(snap_grouped.start_at::date)) as start_date,
        max(coalesce(b.end_at::date, b.ended_at, current_date)) as end_date, -- b.ended_at refers to opt-out date. Naming to be re-factored
        b.contract_id,
        'eor' as feature_category,
        'eor_benefits_meal_voucher' as feature_name,
        'is_enrolled_in_benefits' as metric_name,
        1::integer as metric_result
    from {{ ref('int_ba_benefits') }} as b
        inner join (
            select
                snap.contract_id,
                min(greatest_ignore_nulls(snap.effective_from, snap.dbt_valid_from)) as start_at
            from {{ ref('deel_public__ba_contract_benefits_snapshot') }} as snap
                inner join (
                    select distinct id
                    from {{ ref('deel_public__ba_contract_benefits_snapshot') }}
                    where
                        benefit_id = 109 -- Meal Voucher. This field was only available starting May 2024
                        and _fivetran_deleted = false
                        and (asserted_to > current_timestamp or asserted_to is null)
                ) as type_filter
                    on snap.id = type_filter.id
            where
                snap._fivetran_deleted = false
                and (snap.asserted_to > current_timestamp or snap.asserted_to is null)
                and snap.status = 'ENROLLED'
            group by 1
        ) as snap_grouped
            on b.contract_id = snap_grouped.contract_id
    where
        b.contract_type = 'EOR' -- this metric is only for EOR benefits
        and b.benefit_type = 'MEAL_VOUCHER'
    group by all
),

eor_benefits__is_enrolled_in_benefit_mental_health as ( -- CTE for the is_enrolled_in_benefit_mental_health metric
    select
        greatest_ignore_nulls(min(b.start_at::date), min(snap_grouped.start_at::date)) as start_date,
        max(greatest_ignore_nulls(b.end_at::date, b.ended_at, current_date)) as end_date, -- b.ended_at refers to opt-out date. Naming to be re-factored
        b.contract_id,
        'eor' as feature_category,
        'eor_benefits_mental_health' as feature_name,
        'is_enrolled_in_benefits' as metric_name,
        1::integer as metric_result
    from {{ ref('int_ba_benefits') }} as b

        inner join (
            select
                snap.contract_id,
                min(greatest_ignore_nulls(snap.effective_from, snap.dbt_valid_from)) as start_at
            from {{ ref('deel_public__ba_contract_benefits_snapshot') }} as snap
                inner join (
                    select distinct id
                    from {{ ref('deel_public__ba_contract_benefits_snapshot') }}
                    where
                        benefit_id = 245 -- Mental Health. This field was only available starting May 2024
                        and _fivetran_deleted = false
                        and (asserted_to > current_timestamp or asserted_to is null)
                ) as type_filter
                    on snap.id = type_filter.id
            where
                snap._fivetran_deleted = false
                and (snap.asserted_to > current_timestamp or snap.asserted_to is null)
                and snap.status = 'ENROLLED'
            group by 1
        ) as snap_grouped
            on b.contract_id = snap_grouped.contract_id
    where
        b.contract_type = 'EOR' -- this metric is only for EOR benefits
        and b.benefit_type = 'MENTAL_HEALTH'
    group by all
),

contracts_provided_equipment__count_provided_equipments as ( -- CTE for the count_provided_equipments metric.
    select
        min(equipment_usage_created_at::date) as start_date,
        max(coalesce(equipment_usage_ended_at::date, current_date)) as end_date,
        contract_id,
        'contracts' as feature_category,
        'contracts_provided_equipment' as feature_name,
        'count_provided_equipments' as metric_name,
        count(distinct equipment_id) as metric_result
    from {{ ref('int_provided_equipments') }}
    where
        equipment_usage_created_at is not null
    group by all
),

contracts_hofy_equipment__count_hofy_equipments as ( -- CTE for the count_hofy_equipments metric.
    select
        min(delivered_at::date) as start_date,
        max(coalesce(collection_requested_at::date, current_date)) as end_date,
        contract_id,
        'contracts' as feature_category,
        'contracts_hofy_equipment' as feature_name,
        'count_hofy_equipments' as metric_name,
        count(distinct hofy_equipment_id) as metric_result
    from {{ ref('stg_deel_public__hofy_equipment') }}
    where
        delivered_at is not null
    group by all
),

contracts_travel_insurance__count_travel_insurances as ( -- CTE for the count_travel_insurances metric.
    select
        activated_at::date as start_date,
        coalesce(cancelled_at::date, current_date) as end_date,
        contract_id,
        'contracts' as feature_category,
        'contracts_travel_insurance' as feature_name,
        'count_travel_insurances' as metric_name,
        count(distinct travel_insurance_id) as metric_result
    from {{ ref('stg_deel_public__travel_insurances') }}
    where
        pricing_plan != 'FREE'
        and activated_at is not null
    group by all
),

contracts_multiple_signatories__count_multiple_signatories as ( -- CTE for the count_multiple_signatories metric.
    select
        activated_at::date as start_date, -- activation_date of the contract
        coalesce(deactivated_at::date, current_date) as end_date,  -- deactivation_date of the contract
        contract_id,
        'contracts' as feature_category,
        'contracts_multiple_signatories_adoption' as feature_name,
        'count_contracts_with_multiple_signatories' as metric_name,
        count(distinct contract_id) as metric_result
    from {{ ref('int_ic_contracts') }}
    where
        has_multiple_signatories
    group by all
),

contracts_approval_policies__count_approval_policies as ( -- CTE for the count_approval_policies metric.
    select
        activated_at::date as start_date, -- activation_date of the contract
        coalesce(deactivated_at::date, current_date) as end_date,  -- deactivation_date of the contract
        contract_id,
        'contracts' as feature_category,
        'contracts_approval_policies' as feature_name,
        'count_contracts_with_approval_policies' as metric_name,
        count(distinct contract_id) as metric_result
    from {{ ref('int_ic_contracts') }}
    where
        is_contract_creation_approval_policy_used
    group by all
),

contracts_invoicing_policies__count_invoicing_policies as ( -- CTE for the count_invoicing_policies metric.
    select
        activated_at::date as start_date, -- activation_date of the contract
        coalesce(deactivated_at::date, current_date) as end_date,  -- deactivation_date of the contract
        contract_id,
        'contracts' as feature_category,
        'contracts_invoicing_policies' as feature_name,
        'count_contracts_with_invoicing_policies' as metric_name,
        count(distinct contract_id) as metric_result
    from {{ ref('int_ic_contracts') }}
    where
        work_statement_payment_policy_id is not null
    group by all
),

contracts_ai_sow__count_ai_sow as ( -- CTE for the contracts_ai_sow metric.
    select
        created_at::date as start_date, -- activation_date of the contract
        coalesce(deactivated_at::date, current_date) as end_date,  -- deactivation_date of the contract
        contract_id,
        'contracts' as feature_category,
        'contracts_ai_sow' as feature_name,
        'count_contracts_with_ai_sow' as metric_name,
        count(distinct contract_id) as metric_result
    from {{ ref('int_ic_contracts') }}
    where
        has_ai_generated_sow
    group by all
),

contracts_ic_health_insurance__count_ic_health_insurances as ( -- CTE for the count_ic_health_insurances metric.
    select
        start_date::date as start_date,
        coalesce(cancelled_at::date, current_date) as end_date,
        contract_id,
        'contracts' as feature_category,
        'contracts_ic_health_insurance' as feature_name,
        'count_ic_health_insurances' as metric_name,
        1::integer as metric_result
    from {{ ref('stg_deel_public__health_insurance_enrollments') }}
    where
        start_date <= current_date()
        and (cancelled_at is null or cancelled_at > current_date())
    group by all
),

contracts_wework__count_wework_passes as ( -- CTE for the count_wework_passes metric.
    select
        activated_at::date as start_date,
        coalesce(cancelled_at::date, current_date) as end_date,
        contract_id,
        'contracts' as feature_category,
        'contracts_wework' as feature_name,
        'count_wework_passes' as metric_name,
        count(distinct coworking_accesses_id) as metric_result
    from {{ ref('stg_deel_public__coworking_accesses') }}
    where
        activated_at is not null
        and contract_id is not null
        and vendor_type = 'WEWORK'
    group by all
),

on__count_background_checks as ( -- CTE for the count_background_checks metric
    select
        bc.created_at::date as start_date,
        bc.created_at::date as end_date, -- measuring occurrence as instance in time
        contracts.contract_id,
        'onboarding' as feature_category,
        'background_checks' as feature_name,
        'count_background_checks' as metric_name,
        count(distinct bc.background_check_id) as metric_result
    from {{ ref('stg_deel_verifications__background_checks') }} as bc
        inner join {{ ref('int_contracts') }} as contracts
            on bc.contract_oid = contracts.contract_oid
    group by all
    having count(distinct bc.background_check_id) > 0
),

on__count_background_check_types as ( -- CTE for the count_background_checks metric divided by BGC type
    select
        bc.created_at::date as start_date,
        bc.created_at::date as end_date, -- measuring occurrence as instance in time
        contracts.contract_id,
        'onboarding' as feature_category,
        concat('bgc_', bc.name) as feature_name,
        concat('count_', bc.name, '_bgc') as metric_name,
        count(distinct bc.background_check_id) as metric_result
    from {{ ref('stg_deel_verifications__background_checks') }} as bc
        inner join {{ ref('int_contracts') }} as contracts
            on bc.contract_oid = contracts.contract_oid
    group by all
    having count(distinct bc.background_check_id) > 0
),

gp_expenses__count_expenses as ( -- CTE for the count_expenses metric
    select
        ar.created_at::date as start_date,
        ar.created_at::date as end_date, -- measuring occurrence as instance in time
        c.contract_id,
        'fintech' as feature_category,
        'gp_expenses' as feature_name,
        'count_gp_contracts_w_expenses' as metric_name,
        count(distinct ar.adjustments_id) as metric_result
    from {{ ref('int_adjustments') }} as ar
        left join {{ ref('int_contracts') }} as c
            on ar.contract_oid = c.contract_oid
    where
        ar.contract_type = 'global_payroll'
    group by all
),

contract_feature_union as ( -- Union all contract feature CTE's into one table
    select *
    from eor_expenses__count_expenses

    union all

    select *
    from eor_benefits__is_enrolled_in_benefits

    union all

    select *
    from contracts_provided_equipment__count_provided_equipments

    union all

    select *
    from contracts_hofy_equipment__count_hofy_equipments

    union all

    select *
    from contracts_travel_insurance__count_travel_insurances

    union all

    select *
    from contracts_wework__count_wework_passes

    union all

    select *
    from on__count_background_checks

    union all

    select *
    from on__count_background_check_types

    union all

    select *
    from gp_expenses__count_expenses

    union all

    select *
    from eor_benefits__is_enrolled_in_benefit_healthcare

    union all

    select *
    from eor_benefits__is_enrolled_in_benefit_life_insurance

    union all

    select *
    from eor_benefits__is_enrolled_in_benefit_pension

    union all

    select *
    from eor_benefits__is_enrolled_in_benefit_meal_voucher

    union all

    select *
    from eor_benefits__is_enrolled_in_benefit_mental_health

    union all
    select *
    from contracts_ic_health_insurance__count_ic_health_insurances

    union all
    select *
    from contracts_multiple_signatories__count_multiple_signatories

    union all
    select *
    from contracts_ai_sow__count_ai_sow

    union all
    select *
    from contracts_approval_policies__count_approval_policies

    union all
    select *
    from contracts_invoicing_policies__count_invoicing_policies
),

final as ( -- Join daily_contract_spine to the contract features union cte
    select
        {{ dbt_utils.generate_surrogate_key(
            ['spine.date', 'spine.contract_id', 'cfu.feature_category', 'cfu.feature_name', 'cfu.metric_name']
        ) }} as unique_key,

        spine.date,
        spine.contract_id,
        spine.organization_id,
        spine.contract_type_main,
        cfu.feature_category,
        cfu.feature_name,
        cfu.metric_name,
        cfu.metric_result

    from daily_contract_spine as spine
        left join contract_feature_union as cfu
            on
                spine.date between cfu.start_date and cfu.end_date
                and spine.contract_id = cfu.contract_id
)

select *
from final
