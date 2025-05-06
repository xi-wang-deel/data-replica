-- braze_organizations_contracts.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'braze_cloud_ingestion',
    tags = ['daily']
) }}

{% set benefits = [
    {"key": "healthcare", "type": "HEALTHCARE"},
    {"key": "life_insurance", "type": "LIFE_INSURANCE"},
    {"key": "pension", "type": "PENSION"},
    {"key": "meal_voucher", "type": "MEAL_VOUCHER"},
    {"key": "fertility", "type": "FERTILITY"},
    {"key": "mental_health", "type": "MENTAL_HEALTH"}
] %}

with base_contracts as (
    select * from {{ ref('int_contracts') }}
),

benefits_flags as (
    select
        contract_id,
        {% for b in benefits %}
        max(client_selected_provider_id is not null and benefit_type = '{{ b.type }}') as is_{{ b.key }}_benefit_offered,
        max(is_benefit_mandatory = true and benefit_type = '{{ b.type }}')      as is_{{ b.key }}_benefit_mandatory{% if not loop.last %},{% endif %}
        {% endfor %}
    from {{ ref('int_ba_benefits') }}
    group by contract_id
),

enriched_contracts as (

    select
        bc.organization_id,
        bc.contract_id,
        bc.effective_date::date as effective_date,
        bc.is_active_now,
        bc.is_shielded,
        bc.contract_type,
        bc.created_at,
        bc.contract_country,
        bc.is_hourly_compensation,
        coalesce(bc.has_mobility_management_fee_subscription, false) as has_immigration,
        -- precompute country fields per contract type / benefit for cleaner LISTAGGs
        case when bc.contract_type = 'eor' then bc.contract_country end as eor_country,
        case when bc.contract_type in (
            'payg_tasks', 'pay_as_you_go_time_based', 'ongoing_time_based', 'payg_milestones'
        ) then bc.contract_country end as ic_country,
        case when bc.contract_type = 'global_payroll' then bc.contract_country end as gp_country,
        case when has_immigration = true then bc.contract_country end as immigration_country,
        -- benefit country flags
        {% for b in benefits %}
        case when bf.is_{{ b.key }}_benefit_offered then bc.contract_country end as {{ b.key }}_benefit_available_country,
        case when bf.is_{{ b.key }}_benefit_mandatory then bc.contract_country end as {{ b.key }}_benefit_mandatory_country{% if not loop.last %},{% endif %}
        {% endfor %}

    from base_contracts as bc
        left join benefits_flags as bf
            on bc.contract_id = bf.contract_id
),

final as (

    select
        organization_id,

        min(case when is_active_now then effective_date end) as first_contract_start_date,
        min(case
            when
                is_shielded
                and contract_type in (
                    'payg_tasks', 'pay_as_you_go_time_based', 'ongoing_time_based', 'payg_milestones'
                )
                then created_at
        end) as first_shield_contractor_start_date,

        max(contract_type = 'eor') as has_active_eor,
        max(contract_type in (
            'payg_tasks', 'pay_as_you_go_time_based', 'ongoing_time_based', 'payg_milestones'
        )) as has_active_ic,
        max(contract_type = 'global_payroll') as has_active_gp,
        max(
            is_shielded
            and contract_type in (
                'payg_tasks', 'pay_as_you_go_time_based', 'ongoing_time_based', 'payg_milestones'
            )
        ) as has_active_shield,
        max(has_immigration) as has_active_immigration,
        max(contract_type = 'peo') as has_active_peo,
        max(is_hourly_compensation = true) as has_hourly_compensated_worker,
        listagg(distinct eor_country, ', ') within group (order by eor_country) as active_eor_country_list,
        listagg(distinct ic_country, ', ') within group (order by ic_country) as active_ic_country_list,
        listagg(distinct gp_country, ', ') within group (order by gp_country) as active_gp_country_list,
        listagg(distinct immigration_country, ', ') within group (order by immigration_country) as active_immigration_country_list,
        -- benefit country lists
        {% for b in benefits %}
        listagg(distinct {{ b.key }}_benefit_available_country, ', ') within group (order by {{ b.key }}_benefit_available_country) as {{ b.key }}_benefit_available_country_list,
        listagg(distinct {{ b.key }}_benefit_mandatory_country, ', ') within group (order by {{ b.key }}_benefit_mandatory_country) as {{ b.key }}_benefit_mandatory_country_list{% if not loop.last %},{% endif %}
        {% endfor %},
        count(*) as num_active_contracts

    from enriched_contracts
    where
        is_active_now
    group by 1
    having num_active_contracts > 0
)

select * from final
