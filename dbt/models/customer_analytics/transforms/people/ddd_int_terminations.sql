-- ddd_int_terminations.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'int_ddd_people',
    tags = ['ddd', 'ddd_source'],
    )
}}

with

contracts as (

    select
        c.contract_id,
        c.team_id,
        org.organization_id,
        c.contract_type,
        c.contract_type_main,
        c.status,
        c.timezone,
        c.completed_at,
        c.completion_date
    --         -- Estuary stream currently has too many unknown timezones
    --         convert_timezone(c.timezone, c.completed_at) as completed_at,
    --         convert_timezone(c.timezone, c.completion_date) as completion_date
    from {{ ref('stg_deel_public_stream__contract') }} as c
        left join {{ ref('stg_deel_public_stream__teams') }} as teams
            on c.team_id = teams.team_id
        left join {{ ref('stg_deel_public_stream__organizations') }} as org
            on teams.organization_id = org.organization_id

),

offboarding_reminders as (

    select
        contract_id,
        count(*) as number_of_offboarding_reminders_sent
    from {{ ref('stg_deel_public_stream__contractevents_live') }}
    where
        type = 'EMAIL_SENT'
        and payload_type = 'BULK_REMINDER_OFFBOARDING'
    group by 1

),

contract_terminations as (
    select *
    from {{ ref('stg_deel_public_stream__contract_terminations') }}
    -- keeping last contract id created
    qualify (row_number() over (partition by contract_id order by created_at desc)) = 1
),

terminations as (

    select
        contract_terminations.contract_termination_id as termination_id,
        termination_reasons.termination_reason_id,
        contract_terminations.custom_termination_reason_id,
        contract_terminations.termination_impact_id,
        contract_terminations.contract_id,
        null as termination_executed_by_deel_people_id,
        contracts.contract_type,
        contracts.contract_type_main,
        termination_reasons.termination_reason,
        null as termination_executed_by_name,
        case
            when contract_terminations.initiated_by_side = 'CONTRACTOR' then 'WORKER'
            else contract_terminations.initiated_by_side
        end as termination_initiated_by,
        case
            when contract_terminations.initiated_by_side = 'CONTRACTOR' then 'RESIGNATION'
            else 'TERMINATION'
        end as termination_type,
        null as termination_description, -- Should be contract_terminations.description but it isn't in estuary stream
        case
            when letters.signature_requirement_type = 'LETTER_ALREADY_SIGNED' then 'Added - File Contains Signatures'
            when
                letters.signature_requirement_type = 'CLIENT_AND_WORKER'
                and letters.client_signed_at is not null
                and letters.worker_signed_at is not null
                then 'Added - Signed by both parties on Deel'
            when letters.signature_requirement_type = 'CLIENT_AND_WORKER' and letters.client_signed_at is not null
                then 'Added - Signed by client on Deel'
            when letters.signature_requirement_type = 'NOT_REQUIRED' then 'Added - Signature not needed'
            else 'Not Added'
        end as contractor_termination_letter_status,
        null as hris_confirmed_vacation_days_used,
        null as severance_amount,
        abs(sdf.total) as deposit_refund_amount,
        null as eor_probation_period,
        null as eor_time_off_used_last_year,
        null as eor_time_off_used_current_year,
        contracts.status in ('completed', 'cancelled', 'user_cancelled') and contracts.completed_at < current_date as is_termination_executed,
        contract_terminations.eligible_for_rehire_raw as is_eligible_for_rehire,
        contract_terminations.created_at as termination_created_at,
        contract_terminations.updated_at as termination_updated_at,
        contracts.completed_at::date as termination_end_date,
        null as eor_desired_end_date

    from contract_terminations
        left join {{ ref('stg_deel_public_stream__termination_reasons_live') }} as termination_reasons
            on contract_terminations.termination_reason_id = termination_reasons.termination_reason_id
        left join contracts
            on contract_terminations.contract_id = contracts.contract_id
        left join {{ ref('stg_deel_public_stream__shield_deposit_refunds_live') }} as sdf
            on contract_terminations.contract_id = sdf.contract_id
        left join {{ ref('stg_deel_public_stream__termination_letters_live') }} as letters
            on contract_terminations.termination_letter_id = letters.termination_letter_id
    where
        coalesce(contract_terminations.version_status, 'ACTUAL') = 'ACTUAL'
        and contract_terminations.contract_id not in  -- Hotfix for an edge-case where this contract appears in both IC and HRIS queries.
        (
            1685477, 1215827, 1474730, 1311919, 1454555, 918715,
            1217532, 700159, 1217792, 1082877, 1157621
        )
    -- If the issue persists in the future, we need to tackle the problem at the root.

    union all

    -- For EOR, most fields are kept null to remain compliant. Actual logic is in comments.
    select
        t.termination_id,
        null as termination_reason_id,
        t.custom_termination_reason_id,
        t.termination_impact_id,
        ec.contract_id,
        null as termination_executed_by_deel_people_id,
        c.contract_type,
        c.contract_type_main,
        initcap(replace(t.request_step__reason, '_', ' ')) as termination_reason,
        null as termination_executed_by_name,
        case
            when t.type = 'TERMINATION' then 'CLIENT'
            when t.type = 'RESIGNATION' then 'WORKER'
        end as termination_initiated_by,
        t.type as termination_type,
        t.request_step__reason_detail as termination_description,
        null as contractor_termination_letter_status,
        null as hris_confirmed_vacation_days_used,
        t.severance_amount,
        t.deposit_refund_data['amount']::float as deposit_refund_amount,
        eor_sow.probation_period as eor_probation_period,
        t.request_data['timeOffUsedDaysByYear'][(year(current_date) - 1)::string]::int as eor_time_off_used_last_year,
        t.request_data['timeOffUsedDaysByYear'][year(current_date)::string]::int as eor_time_off_used_current_year,

        -- In-app report has pending_steps and completed_steps, but these are presumably not compliant.
        -- The logic for these steps is also not saved to any DB, just backend code.

        c.status in ('completed', 'cancelled', 'user_cancelled')
        and (t.status = 'COMPLETED' or c.completed_at < current_date) as is_termination_executed,
        case
            when lower(t.is_eligible_for_rehire) in ('true', 'yes') then 'YES'
            when lower(t.is_eligible_for_rehire) in ('false', 'no') then 'NO'
            else t.is_eligible_for_rehire
        end as is_eligible_for_rehire,
        -- Before the termination is completed, employees cannot see the termination request date
        iff(is_termination_executed = true, t.created_at, null) as termination_created_at,
        t.updated_at as termination_updated_at,
        coalesce(t.end_date::date, iff(is_termination_executed = true, c.completed_at::date, null)) as termination_end_date,
        t.desired_end_date as eor_desired_end_date

    from {{ ref('stg_deel_eor_experience__termination_flows') }} as t
        inner join {{ ref('stg_deel_public_stream__eorcontracts') }} as ec
            on t.eor_contract_id = ec.eor_contract_id
        inner join contracts as c
            on ec.contract_id = c.contract_id
        left join {{ ref('stg_deel_public_stream__eorsow') }} as eor_sow
            on
                t.eor_contract_id = eor_sow.eor_contract_id
                and eor_sow.status = 'active'
    where t.status != 'CANCELLED'

    union all

    select
        t.peo_employee_termination_id as termination_id,
        null as termination_reason_id,
        case
            when t.custom_termination_reason_id is null then null
            else try_cast(t.custom_termination_reason_id as numeric)
        end as custom_termination_reason_id,
        t.termination_impact_id,
        peo.deel_contract_id as contract_id,
        null as termination_executed_by_deel_people_id,
        c.contract_type,
        c.contract_type_main,
        htr.termination_reason,
        null as termination_executed_by_name,
        case
            when t.type = 'TERMINATION' then 'CLIENT'
            when t.type = 'RESIGNATION' then 'WORKER'
        end as termination_initiated_by,
        t.type as termination_type,
        t.reason as termination_description,
        null as contractor_termination_letter_status,
        null as hris_confirmed_vacation_days_used,
        t.severance_amount,
        null as deposit_refund_amount,
        null as eor_probation_period,
        null as eor_time_off_used_last_year,
        null as eor_time_off_used_current_year,
        c.status in ('completed', 'cancelled', 'user_cancelled') and t.status = 'EXECUTED' as is_termination_executed,
        null as is_eligible_for_rehire,
        t.created_at as termination_created_at,
        t.updated_at as termination_updated_at,
        coalesce(peo.deactivated_at::date, c.completed_at::date) as termination_end_date,
        null as eor_desired_end_date

    from {{ ref('stg_deel_peo_stream__peo_employee_terminations') }} as t
        inner join {{ ref('stg_deel_peo_stream__peo_contracts') }} as peo
            on t.peo_contract_id = peo.id
        left join contracts as c
            on peo.deel_contract_id = c.contract_id
        left join {{ ref('stg_deel_public_stream__hris_termination_reasons') }} as htr
            on
                t.deel_termination_reason_id = htr.termination_reason_public_id
                and htr.is_peo = true

    union all

    select
        t.termination_id,
        t.termination_reason_id,
        t.custom_termination_reason_id,
        t.termination_impact_id,
        t.contract_id,
        executed_by_profile.hris_profile_oid as termination_executed_by_deel_people_id,
        c.contract_type,
        c.contract_type_main,
        htr.termination_reason,
        executed_by_profile.preferred_name as termination_executed_by_name,
        case
            when t.is_voluntary = true then 'WORKER'
            when t.is_voluntary = false then 'CLIENT'
        end as termination_initiated_by,
        case
            when t.is_voluntary = true then 'RESIGNATION'
            when t.is_voluntary = false then 'TERMINATION'
        end as termination_type,
        null as termination_description,
        null as contractor_termination_letter_status,
        t.confirmed_vacation_days_used as hris_confirmed_vacation_days_used,
        htsr.amount as severance_amount, -- Double-check this. Might need terminationStep amount for HRIS
        null as deposit_refund_amount,
        null as eor_probation_period,
        null as eor_time_off_used_last_year,
        null as eor_time_off_used_current_year,
        c.status in ('completed', 'cancelled', 'user_cancelled') and t.status = 'EXECUTED' as is_termination_executed,
        t.eligible_for_rehire_raw as is_eligible_for_rehire,
        t.created_at as termination_created_at,
        t.updated_at as termination_updated_at,
        t.effective_from as termination_end_date,
        null as eor_desired_end_date
    from {{ ref('stg_deel_public_stream__hris_termination_details') }} as t
        left join {{ ref('stg_deel_public_stream__hris_termination_reasons') }} as htr
            on t.termination_reason_id = htr.termination_reason_id
        left join {{ ref('stg_deel_public_stream__hris_termination_severance_requests_live') }} as htsr
            on t.termination_id = htsr.termination_details_id
        left join {{ ref('stg_deel_public_stream__hris_profiles') }} as executed_by_profile
            on t.executed_by = executed_by_profile.user_id
        inner join contracts as c
            on t.contract_id = c.contract_id
    where t.status != 'CANCELED'
    qualify row_number() over (
        partition by t.contract_id order by
            case
                when t.status = 'EXECUTED' then 0
                when t.status = 'PENDING' then 1
                when t.status = 'REQUESTED' then 2
                else 3
            end
    ) = 1

),

final as (

    select

        -- Primary Key
        {{ dbt_utils.generate_surrogate_key(['t.termination_id', 't.contract_id']) }} as termination_id,

        -- ID's
        t.contract_id,

        -- Strings
        -- To-Do: Include Worker Name
        t.contract_type,
        t.contract_type_main,
        t.termination_reason,
        ctr.name as custom_termination_reason,
        ctr.description as custom_termination_description,
        term_impact.termination_impact,
        t.termination_initiated_by,
        t.termination_executed_by_deel_people_id,
        t.termination_executed_by_name,
        t.termination_type,
        t.termination_description,
        t.contractor_termination_letter_status,

        -- Numerics
        coalesce(reminders.number_of_offboarding_reminders_sent, 0) as number_of_offboarding_reminders_sent,
        t.severance_amount,
        t.deposit_refund_amount,
        t.hris_confirmed_vacation_days_used,
        t.eor_time_off_used_last_year,
        t.eor_time_off_used_current_year,

        -- Booleans
        t.is_termination_executed,
        t.is_eligible_for_rehire,

        -- Dates
        -- If termination_end_date is in the past but termination has not yet been executed, nullify termination_end_date
        iff(t.is_termination_executed or t.termination_end_date::date > current_date, t.termination_end_date::date, null) as termination_end_date,
        t.eor_desired_end_date,

        -- Timestamps
        t.termination_created_at,
        t.termination_updated_at

    from terminations as t
        left join {{ ref('stg_deel_public_stream__custom_termination_reasons_live') }} as ctr
            on t.custom_termination_reason_id = ctr.custom_termination_reason_id
        left join {{ ref('stg_deel_public_stream__termination_impacts') }} as term_impact
            on t.termination_impact_id = term_impact.termination_impact_id
        left join offboarding_reminders as reminders
            on t.contract_id = reminders.contract_id

)

select *
from final
