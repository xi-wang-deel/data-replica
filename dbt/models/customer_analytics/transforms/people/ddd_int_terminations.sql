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
        contract_id,
        team_id,
        contract_type,
        contract_type_main,
        status,
        timezone,
        convert_timezone(timezone, completed_at) as completed_at,
        convert_timezone(timezone, completion_date) as completion_date
    from {{ ref('stg_deel_public__contract') }}

),

terminations as (

    select
        contract_terminations.contract_termination_id as termination_id,
        termination_reasons.termination_reason_id,
        contract_terminations.termination_impact_id,
        contract_terminations.contract_id,
        contracts.contract_type,
        contracts.contract_type_main,
        termination_reasons.termination_reason,
        case
            when contract_terminations.initiated_by_side = 'CONTRACTOR' then 'WORKER'
            else contract_terminations.initiated_by_side
        end as termination_initiated_by,
        contract_terminations.description as termination_description,
        contracts.status in ('completed', 'cancelled', 'user_cancelled') and contracts.completed_at < current_date as is_termination_executed,
        contract_terminations.created_at as termination_created_at,
        contract_terminations.updated_at as termination_updated_at,
        contracts.completed_at::date as termination_end_date

    from {{ ref('stg_deel_public__contract_terminations') }} as contract_terminations
        left join {{ ref('stg_deel_public__termination_reasons') }} as termination_reasons
            on contract_terminations.termination_reason_id = termination_reasons.termination_reason_id
        left join contracts
            on contract_terminations.contract_id = contracts.contract_id
    where coalesce(contract_terminations.version_status, 'ACTUAL') = 'ACTUAL'

    union all

    -- For EOR, most fields are kept null to remain compliant. Actual logic is in comments.
    select
        t.termination_id,
        null as termination_reason_id,
        null as termination_impact_id, -- t.termination_impact_id,
        ec.contract_id,
        c.contract_type,
        c.contract_type_main,
        null as termination_reason, -- initcap(replace(t.request_step__reason, '_', ' ')) as termination_reason,
        --         case
        --             when t.type = 'TERMINATION' then 'CLIENT'
        --             when t.type = 'RESIGNATION' then 'WORKER'
        --         end as termination_initiated_by,
        null as termination_initiated_by,
        null as termination_description, -- t.request_step__reason_detail as termination_description,
        c.status in ('completed', 'cancelled', 'user_cancelled')
        and (t.status = 'COMPLETED' or c.completed_at < current_date) as is_termination_executed,
        null as termination_created_at, -- t.created_at as termination_created_at,
        null as termination_updated_at, -- t.updated_at as termination_updated_at,
        coalesce(t.end_date::date, iff(is_termination_executed = true, c.completed_at::date, null)) as termination_end_date

    from {{ ref('stg_deel_eor_experience__termination_flows') }} as t
        inner join {{ ref('stg_deel_public__eor_contracts') }} as ec
            on t.eor_contract_id = ec.eor_contract_id
        inner join contracts as c
            on ec.contract_id = c.contract_id
    where t.status != 'CANCELLED'

    union all

    select
        t.peo_employee_termination_id as termination_id,
        null as termination_reason_id,
        t.termination_impact_id,
        peo.deel_contract_id as contract_id,
        c.contract_type,
        c.contract_type_main,
        htr.termination_reason,
        case
            when t.type = 'TERMINATION' then 'CLIENT'
            when t.type = 'RESIGNATION' then 'WORKER'
        end as termination_initiated_by,
        t.reason as termination_description,
        c.status in ('completed', 'cancelled', 'user_cancelled') and t.status = 'EXECUTED' as is_termination_executed,
        t.created_at as termination_created_at,
        t.updated_at as termination_updated_at,
        coalesce(peo.deactivated_at::date, c.completed_at::date) as termination_end_date

    from {{ ref('stg_deel_peo__peo_employee_terminations') }} as t
        inner join {{ ref('stg_deel_peo__peo_contracts') }} as peo
            on t.peo_contract_id = peo.id
        left join contracts as c
            on peo.deel_contract_id = c.contract_id
        left join {{ ref('stg_deel_public__hris_termination_reasons') }} as htr
            on
                t.deel_termination_reason_id = htr.termination_reason_public_id
                and htr.is_peo = true

    union all

    select
        t.termination_id,
        t.termination_reason_id,
        t.termination_impact_id,
        t.contract_id,
        c.contract_type,
        c.contract_type_main,
        htr.termination_reason,
        case
            when t.is_voluntary = true then 'WORKER'
            when t.is_voluntary = false then 'CLIENT'
        end as termination_initiated_by,
        null as termination_description,
        c.status in ('completed', 'cancelled', 'user_cancelled') and t.status = 'EXECUTED' as is_termination_executed,
        t.created_at as termination_created_at,
        t.updated_at as termination_updated_at,
        coalesce(t.effective_from, t.end_date) as termination_end_date
    from {{ ref('stg_deel_public__hris_termination_details') }} as t
        left join {{ ref('stg_deel_public__hris_termination_reasons') }} as htr
            on t.termination_reason_id = htr.termination_reason_id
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
        t.termination_reason_id,
        t.termination_impact_id,

        -- Strings
        -- To-Do: Include Worker Name
        t.contract_type,
        t.contract_type_main,
        t.termination_reason,
        term_impact.termination_impact,
        t.termination_initiated_by,
        t.termination_description,

        -- Booleans
        t.is_termination_executed,

        -- Dates
        -- If termination_end_date is in the past but termination has not yet been executed, nullify termination_end_date
        iff(t.is_termination_executed or t.termination_end_date::date > current_date, t.termination_end_date::date, null) as termination_end_date,

        -- Timestamps
        t.termination_created_at,
        t.termination_updated_at

    from terminations as t
        left join {{ ref('stg_deel_public__termination_impacts') }} as term_impact
            on t.termination_impact_id = term_impact.termination_impact_id

)

select *
from final
