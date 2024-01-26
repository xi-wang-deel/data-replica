-- dim_eor_contracts.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'eor',
    tags = ['hourly', 'eor']
) }}

with

has_invoices_w_mobility_revenue as (
    select distinct contract_id
    from
        {{ ref('int_eor_revenues') }}
    where mobility_revenue_usd > '0'
),

has_invoices_w_mobility_mgmt_fee as (
    select distinct contract_id
    from
        {{ ref('int_eor_revenues') }}
    where mobility_management_fee_usd > '0'
),

terminations as (
    select t.*
    from {{ ref('int_eor_termination_flows') }} as t
    where
        t.status != 'CANCELLED'
        and t.cancelled_at is null
    qualify row_number() over (partition by t.eor_contract_id order by t.created_at desc) = 1
),

-- All other CTEs below (excl. the final CTE) are to be either re-worked or deprecated

-- To do: Rework this field, as the current model depends on snapshots
ammendments_count as (
    select
        ch.contract_id,
        count(*) as ammendments_count
    from {{ ref('fact_contract_statuses_history') }} as ch
    where ch.is_quote_ammendment = 1
    group by 1
),

-- To do: Deprecate healthcare changelogs once migration is done (c/o Luiza)

health_plan_changes as (
    select
        eor_contract_id,
        dbt_valid_from,
        dbt_valid_to,
        health_plan_id,
        lag(health_plan_id) over (partition by eor_contract_id order by dbt_valid_from) as previous_health_plan_id
    from
        {{ ref('eor_contract_snapshot') }}
    qualify
        row_number() over (partition by eor_contract_id order by dbt_valid_from) != 1
        and coalesce(lag(health_plan_id) over (partition by eor_contract_id order by dbt_valid_from), 0) != coalesce(health_plan_id, 0)
),

last_health_plan_update as (
    select
        eor_contract_id,
        min(dbt_valid_from) as health_plan_enrolled_at,
        max(dbt_valid_from) as health_plan_updated_at
    from health_plan_changes
    group by 1
),

employee_selected_health_plan_changes as (
    select
        eor_contract_id,
        dbt_valid_from,
        dbt_valid_to,
        employee_selected_health_plan_id,
        lag(employee_selected_health_plan_id) over (partition by eor_contract_id order by dbt_valid_from) as previous_health_plan_id
    from
        {{ ref('eor_contract_snapshot') }}
    qualify
        coalesce(lag(employee_selected_health_plan_id) over (partition by eor_contract_id order by dbt_valid_from), 0)
        != coalesce(employee_selected_health_plan_id, 0)
),

last_employee_selected_health_plan_update as (
    select
        eor_contract_id,
        min(dbt_valid_from) as health_plan_enrolled_at,
        max(dbt_valid_from) as health_plan_updated_at
    from employee_selected_health_plan_changes
    group by 1
),

was_first_time_healthcare_enrolled as (
    select
        eor_contract_id,
        min(dbt_valid_from) as first_time_healthcare_enrolled
    from
        {{ ref('eor_contract_snapshot') }}
    where health_insurance_plan_status = 'SIGNED_UP'
    group by 1
),

was_first_time_healthcare_offered as (
    select
        eor_contract_id,
        min(dbt_valid_from) as first_time_healthcare_offered
    from
        {{ ref('eor_contract_snapshot') }}
    where health_insurance_offer_status = 'OFFERED'
    group by 1
),

-- To do: Deprecate all "change" fields that rely on snapshots.

eor_contract_changes as (
    select
        eor_contract_id,
        dbt_valid_from,
        dbt_valid_to
    from
        {{ ref('eor_contract_snapshot') }}
    qualify
        row_number() over (partition by eor_contract_id order by dbt_valid_from) != 1
        and (
            coalesce(lag(employment_country) over (partition by eor_contract_id order by dbt_valid_from), '0') != coalesce(employment_country, '0')
            or coalesce(lag(employment_state) over (partition by eor_contract_id order by dbt_valid_from), '0') != coalesce(employment_state, '0')
            or coalesce(lag(health_allowance) over (partition by eor_contract_id order by dbt_valid_from), '0') != coalesce(health_allowance, '0')
            or coalesce(lag(health_settings['healthCoverAll']::text) over (partition by eor_contract_id order by dbt_valid_from), '')
            != coalesce(health_settings['healthCoverAll']::text, '')
            or coalesce(lag(health_settings['healthCoverDependents']::text) over (partition by eor_contract_id order by dbt_valid_from), '')
            != coalesce(health_settings['healthCoverDependents']::text, '')
        )
),

last_eor_contract_changes as (
    select
        eor_contract_id,
        max(dbt_valid_from) as eor_contract_updated_at
    from eor_contract_changes
    group by 1
),

eor_sow_changes as (
    select
        eor_contract_id,
        dbt_valid_from,
        dbt_valid_to
    from
        {{ ref('eor_sow_snapshot') }}
    where
        status = 'active'
    qualify
        row_number() over (partition by eor_contract_id order by dbt_valid_from) != 1
        and (
            coalesce(lag(start_date) over (partition by eor_contract_id order by dbt_valid_from), '2000-01-01') != coalesce(start_date, '2000-01-01')
            or coalesce(lag(end_date) over (partition by eor_contract_id order by dbt_valid_from), '2000-01-01') != coalesce(end_date, '2000-01-01')
            or coalesce(lag(late_start_date) over (partition by eor_contract_id order by dbt_valid_from), '2000-01-01')
            != coalesce(late_start_date, '2000-01-01')
            or coalesce(lag(employee_legal_name) over (partition by eor_contract_id order by dbt_valid_from), '') != coalesce(employee_legal_name, '')
            or coalesce(lag(employee_email) over (partition by eor_contract_id order by dbt_valid_from), '') != coalesce(employee_email, '')
            or coalesce(lag(salary) over (partition by eor_contract_id order by dbt_valid_from), 0) != coalesce(salary, 0)
        )
),

last_eor_sow_changes as (
    select
        eor_contract_id,
        max(dbt_valid_from) as eor_sow_updated_at
    from eor_sow_changes
    group by 1
),

contract_changes as (
    select
        contract_id,
        dbt_valid_from,
        dbt_valid_to
    from
        {{ ref('contract_snapshot') }}
    qualify
        row_number() over (partition by contract_id order by dbt_valid_from) != 1
        and (
            coalesce(lag(effective_date) over (partition by contract_id order by dbt_valid_from), '2000-01-01')
            != coalesce(effective_date, '2000-01-01')
            or coalesce(lag(completed_at) over (partition by contract_id order by dbt_valid_from), '2000-01-01')
            != coalesce(completed_at, '2000-01-01')
            or coalesce(lag(currency) over (partition by contract_id order by dbt_valid_from), '') != coalesce(currency, '')
        )
),

last_contract_changes as (
    select
        contract_id,
        max(dbt_valid_from) as contract_updated_at
    from contract_changes
    group by 1
),

contractor_changes as (
    select
        id as profile_id,
        dbt_valid_from,
        dbt_valid_to
    from
        {{ ref('deel_public__profile_snapshot') }}
    where profile_type = 'contractor'
    qualify
        row_number() over (partition by id order by dbt_valid_from) != 1
        and (
            coalesce(lag(company['personal']['firstName']::varchar) over (partition by id order by dbt_valid_from), '')
            != coalesce(company['personal']['firstName']::varchar, '')
            or coalesce(lag(company['personal']['lastName']::varchar) over (partition by id order by dbt_valid_from), '')
            != coalesce(company['personal']['lastName']::varchar, '')
            or coalesce(lag(company['personal']['birthDate']::varchar) over (partition by id order by dbt_valid_from), '')
            != coalesce(company['personal']['birthDate']::varchar, '')
            or coalesce(lag(company['personal']['country']::varchar) over (partition by id order by dbt_valid_from), '')
            != coalesce(company['personal']['country']::varchar, '')
            or coalesce(lag(company['personal']['city']::varchar) over (partition by id order by dbt_valid_from), '')
            != coalesce(company['personal']['city']::varchar, '')
            or coalesce(lag(company['personal']['street']::varchar) over (partition by id order by dbt_valid_from), '')
            != coalesce(company['personal']['street']::varchar, '')
            or coalesce(lag(company['personal']['zip']::varchar) over (partition by id order by dbt_valid_from), '')
            != coalesce(company['personal']['zip']::varchar, '')
            or lag(coalesce(
                company['personal']['province']::varchar,
                company['province']::varchar,
                company['state']::varchar,
                company['personal']['state']::varchar,
                ''
            ))
                over (partition by id order by dbt_valid_from
                )
            != coalesce(
                company['personal']['province']::varchar,
                company['province']::varchar,
                company['state']::varchar,
                company['personal']['state']::varchar,
                ''
            )
        )
),

last_contractor_changes as (
    select
        profile_id,
        max(dbt_valid_from) as contractor_updated_at
    from contractor_changes
    group by 1
),

final as (
    select
        ec.*,
        aco.ammendments_count,

        -- int_contracts fields
        c.is_active_now,
        array_cat(
            coalesce(c.current_tags, []),
            coalesce(empc.current_tags, [])
        ) as current_tags,

        -- Mobility Fields
        himr.contract_id is not null as has_mobility_revenue,
        himmf.contract_id is not null as has_mobility_management_fee_revenue,

        -- SOW fields; Exclude those that are already in int_eor_contracts, as we only want the "miscellaneous" fields
        {{ dbt_utils.star(from=ref('int_eor_sow'),
                          except=[
                                    'start_date', 'late_start_date', 'probation_period', 'end_date',
                                    'effective_date', 'status', 'is_initial', 'amendment_type', 'scope',
                                    'job_title', 'employee_legal_name', 'employee_email', 'employee_address',
                                    'employee_nationality', 'employee_personal_id', 'employment_type',
                                    'employee_qualification', 'time_off_type', 'sent_to_client_at',
                                    'sent_to_employee_at', 'employer_cost', 'salary', 'salary_usd',
                                    'variable', 'has_variable_compensation', 'annual_variable_compensation',
                                    'organization_type', 'holidays_type', 'probation_period_type',
                                    'probation_period', 'has_probation_period', 'management_fee_usd',
                                    'management_fee', 'health_benefit', 'salary_effective_timezone',
                                    'salary_effective_at'
                                ],
                          relation_alias = 'es', prefix = 'SOW_') }},

        -- EOR fields; Exclude those that are already in int_eor_contracts, as we only want the "miscellaneous" fields
        {{ dbt_utils.star(from=ref('int_eors'),
                          except=['eor_id', 'is_internal', 'eor_type', 'has_work_visa','eor_profile_id', 'eor_taxdata_id',
                                  'eor_internal_name', 'eor_name', 'eor_email','eor_legal_name', 'eor_state', 'eor_city',
                                  'eor_address', 'eor_zip'],
                                  relation_alias = 'eors', prefix = 'EOR_') }},

        -- Team Fields
        {{ dbt_utils.star(from=ref('base_team'),
                          except=['team_id', 'organization_id'],
                                  relation_alias = 'team', prefix = 'TEAM_') }},

        -- I9 Fields
        {{ dbt_utils.star(from=ref('stg_deel_public__i9_sections_1'),
                          except=['contract_id'],
                                  relation_alias = 'i9_1', prefix = 'I9_SECTIONS_1_') }},
        {{ dbt_utils.star(from=ref('stg_deel_public__i9_sections_2'),
                          except=['contract_id'],
                                  relation_alias = 'i9_2', prefix = 'I9_SECTIONS_2_') }},
        -- Deposit Fields
        depo.currency as deposit_currency,
        {{ dbt_utils.star(from=ref('int_master_eor_deposits'),
                          except=['eor_contract_id', 'contract_id', 'currency'],
                                  relation_alias = 'depo') }},

        -- Onboarding fields
        onb.eor_contract_id is not null as has_onboarding_details,
        onb.current_step = 'Cancelled' as onboarding_is_cancelled,
        {{ dbt_utils.star(from=ref('base_eor_employee_onboarding_flows'), except=['eor_contract_id'],
                          relation_alias = 'onb', prefix = 'ONBOARDING_') }},

        -- Termination fields
        t.eor_contract_id is not null as has_termination_details,
        iff(t.status in ('AWAITING_REFUND', 'AWAITING_TRIAGE', 'PROCESSING'), 1, 0) as is_termination_in_progress,
        iff(t.status in ('COMPLETED'), 1, 0) as is_termination_completed,
        iff(t.created_at < ec.end_of_probation_period, true, false) as has_termination_requested_during_probation_period,
        convert_timezone(ec.timezone, t.desired_end_date) as requested_termination_timezone,
        {{ dbt_utils.star(from=ref('int_eor_termination_flows'), except=['eor_contract_id', 'desired_end_date'],
                          relation_alias = 't', prefix = 'TERMINATION_') }},

        -- To consider: Should we add organization-level fields?

        -- To re-work/deprecate: The next block of fields is very rarely used, and dependent on snapshots
        lhpu.health_plan_updated_at,
        lhpu.health_plan_enrolled_at,
        leshpu.health_plan_updated_at as employee_selected_health_plan_updated_at,
        leshpu.health_plan_enrolled_at as employee_selected_health_plan_enrolled_at,
        wftho.first_time_healthcare_offered,
        wfthe.first_time_healthcare_enrolled,
        iff(wftho.first_time_healthcare_offered is null, false, true) as was_healthcare_ever_offered,
        iff(wfthe.first_time_healthcare_enrolled is null, false, true) as was_healthcare_ever_enrolled,
        {{ dbt_greatest(['ec.eor_contract_updated_at', 'lesc.eor_sow_updated_at']) }} as updated_at,
        {{ dbt_greatest(['lecc.eor_contract_updated_at', 'lesc.eor_sow_updated_at', 'lcc.contract_updated_at', 'lconc.contractor_updated_at']
        ) }} as start_end_date_updated_at --noqa: PRS

    from
        -- Main joins
        {{ ref('int_eor_contracts') }} as ec
        left join {{ ref('base_eor_employee_onboarding_flows') }} as onb
            on ec.eor_contract_id = onb.eor_contract_id
        left join {{ ref('int_contracts') }} as c
            on ec.contract_id = c.contract_id
        left join {{ ref('int_contracts') }} as empc
            on ec.employee_contract_id = empc.contract_id
        left join terminations as t
            on ec.eor_contract_id = t.eor_contract_id
        left join {{ ref('int_eor_sow') }} as es
            on ec.active_eor_sow_id = es.eor_sow_id
        left join {{ ref('int_eors') }} as eors
            on ec.eor_id = eors.eor_id
        left join {{ ref('base_team') }} as team
            on ec.team_id = team.team_id
        left join {{ ref('master_eor_deposits') }} as depo
            on ec.contract_id = depo.contract_id
        left join {{ ref('stg_deel_public__i9_sections_1') }} as i9_1
            on ec.employee_contract_id = i9_1.contract_id
        left join {{ ref('stg_deel_public__i9_sections_2') }} as i9_2
            on ec.employee_contract_id = i9_2.contract_id
        left join has_invoices_w_mobility_revenue as himr
            on ec.contract_id = himr.contract_id
        left join has_invoices_w_mobility_mgmt_fee as himmf
            on ec.contract_id = himmf.contract_id

        -- Other joins
        left join ammendments_count as aco
            on ec.contract_id = aco.contract_id
        -- Once healthcare enrolment reports are migrated, deprecate these columns
        -- Check with @Maciej before deprecating incase of non-healthcare updated field
        left join last_health_plan_update as lhpu
            on ec.eor_contract_id = lhpu.eor_contract_id
        left join last_employee_selected_health_plan_update as leshpu
            on ec.eor_contract_id = leshpu.eor_contract_id
        left join last_eor_contract_changes as lecc
            on ec.eor_contract_id = lecc.eor_contract_id
        left join last_eor_sow_changes as lesc
            on ec.eor_contract_id = lesc.eor_contract_id
        left join last_contract_changes as lcc
            on ec.contract_id = lcc.contract_id
        left join last_contractor_changes as lconc
            on ec.employee_profile_id = lconc.profile_id
        left join was_first_time_healthcare_offered as wftho
            on ec.eor_contract_id = wftho.eor_contract_id
        left join was_first_time_healthcare_enrolled as wfthe
            on ec.eor_contract_id = wfthe.eor_contract_id

)

-- Keeping column order so that columns from different business areas (SOW, Onboardings, Terminations) are together
select *
from final
