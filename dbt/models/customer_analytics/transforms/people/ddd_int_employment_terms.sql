-- ddd_int_employment_terms.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'int_ddd_people',
    tags = ['ddd', 'ddd_source'],
    enabled = False
    )
}}

/*
    CTEs with data sources
 */
with contracts as (
    select
        contract_oid,
        contract_id,
        status as contract_status,
        hris_profile_id,
        contract_type_main,
        contract_type,
        completion_date::date as completion_date,
        iff(completed_at::date <= current_date, completed_at::date, null) as actual_end_date
    from {{ ref('stg_deel_public_stream__contract') }}
),

/* MAIN SOURCE WITH ACTIVE EMPLOYMENT TERM FOR ALL CONTRACTS: HRIS, PEO, GP, IC AND EOR */
base_hris_employments as ( --one row per contract / hris_employment_id
    select
        s_hc.hris_compensation_id,
        s_he.hris_employment_id,
        s_he.hris_profile_id,
        s_he.contract_oid,
        s_he.team_id,
        s_he.client_legal_entity_id,
        s_he.job_title,
        s_he.seniority_level,
        s_he.hiring_status,
        s_he.name,
        s_he.state,
        s_he.country,
        s_hc.scale as compensation_scale,
        s_hc.currency as compensation_currency,
        s_hc.rate as compensation_rate,
        s_he.is_primary,
        s_he.start_date,
        s_he.completion_date as expected_end_date,
        to_timestamp_ntz(s_hc.created_at) as hris_compensation_created_at
    from {{ ref('stg_deel_public_stream__hris_employments') }} as s_he
        left join {{ ref('stg_deel_public_stream__hris_compensations') }} as s_hc
            on s_he.hris_employment_id = s_hc.hris_employment_id
        inner join contracts as c
            on s_he.contract_oid = c.contract_oid
    /*  Accepting NULL in compensation_type because some contracts are missing from hris_compensations but not from hris_employments
        Most of PAYG milestones (IC) contracts match the case above with only 0.3% having a record in compensation table
     */
    where
        (
            s_hc.compensation_type = 'MAIN'
            or s_hc.compensation_type is null
            or (s_hc.compensation_type = 'VARIABLE' and c.contract_type in ('payg_tasks', 'payg_milestones', 'pay_as_you_go_time_based'))
        )
    /* temporary solution to only get one records from hris_compensations
        for contract_type in ('payg_tasks', 'payg_milestones', 'pay_as_you_go_time_based')with MAIN and VARIABLE compensation
        The only calculation for salary/compensation/earning for these contract types comes from invoice
        therefore the rate and scale from hris_compensations they are not being used in this code
     */
    qualify row_number() over (partition by s_he.contract_oid order by 1) = 1
),

/* ALL EMPLOYMENT TERMS FOR EOR, GP AND PEO */
base_employment_terms as ( --could have multiples rows per contract
    select
        s_et.employment_terms_id,
        s_e.contract_oid,
        lower(s_et.status) as employment_term_status,
        s_et.type as employee_type,
        s_et.job_title,
        s_et.scope,
        s_et.department,
        s_et.division,
        s_et.scale as compensation_scale,
        s_et.pay_currency as compensation_currency,
        s_et.rate as compensation_rate,
        s_et.effective_date as employment_term_effective_date,
        -- some contracts have the same created_at, fivetran_synced_at and status. Need to order by multiples fields
        row_number() over (partition by s_e.employment_id order by s_et.created_at desc, employment_term_status asc, s_et.rate desc) as rn
    from {{ ref('stg_deel_employments_stream__employments') }} as s_e
        left join {{ ref('stg_deel_employments_stream__employment_terms') }} as s_et
            on s_e.employment_id = s_et.employment_id
),

/* ALL WORK STATEMENT TERMS FOR ALL CONTRACT TYPES, EXCEPT HRIS */
base_work_statements as ( --could have multiples rows per contract
    select
        i_ws.work_statement_id::string as work_statement_id,
        i_ws.contract_id,
        c.contract_oid,
        c.contract_type,
        c.contract_type_main,
        i_ws.job_title_name as job_title,
        i_ws.scope,
        i_ws.status as employment_term_status,
        i_ws.currency as compensation_currency,
        i_ws.rate as compensation_rate,
        i_ws.scale as compensation_scale,
        i_ws.cycle_scale as payment_cycle_scale,
        to_timestamp_ntz(i_ws.completion_date)::date as expected_end_date,
        coalesce(i_ws.to_be_applied_date, i_ws.effective_plain_date) as employment_term_effective_date
    from {{ ref('stg_deel_public_stream__workstatements') }} as i_ws
        left join contracts as c
            on i_ws.contract_id = c.contract_id
    qualify row_number() over (partition by i_ws.contract_id, i_ws.status order by i_ws.created_at desc) = 1
    -- this filter is for pipeline bug on 10-07-2024 due to two work statements for contractid (1183950) being active at the same time
),

base_hourly_eor as ( --to be fix scale and rate for HOURLY EOR contracts
    select
        contract_oid,
        contract_hourly_rate as compensation_rate,
        'hourly' as compensation_scale
    from {{ ref('stg_deel_time_tracking_stream__contracts') }}
    where
        contract_type = 'EOR'
        and is_hourly
),

/*
    EOR SOW for compensation information for EOR contracts
        without compensation data in public.hris_compensation table
 */

eor_sow as (
    select
        ec.contract_id,
        c.contract_oid,
        es.job_title,
        es.salary as compensation_rate,
        es.currency as compensation_currency,
        'annual' as compensation_scale,
        es.effective_date,
        es.status,
        es.scope
    from {{ ref('stg_deel_public_stream__eorsow') }} as es
        inner join {{ ref('stg_deel_public_stream__eorcontracts') }} as ec
            on es.eor_contract_id = ec.eor_contract_id
        inner join contracts as c
            on ec.contract_id = c.contract_id
),

/* Getting the missing OIDs in public.hris_employments
    Mainly contracts with cancelled and user_cancelled status
*/
missing_contracts as (
    select
        contracts.contract_oid,
        base_employment_terms.employment_terms_id,
        base_employment_terms.scope,
        base_employment_terms.job_title,
        base_employment_terms.compensation_scale,
        base_employment_terms.compensation_currency,
        base_employment_terms.compensation_rate,
        base_employment_terms.employment_term_effective_date,
        base_employment_terms.employment_term_status,
        base_employment_terms.department,
        base_employment_terms.division
    from contracts
        left join base_hris_employments
            on contracts.contract_oid = base_hris_employments.contract_oid
        left join base_employment_terms
            on contracts.contract_oid = base_employment_terms.contract_oid
    where
        base_hris_employments.hris_profile_id is null
        and base_employment_terms.employment_term_status = 'active'
        and contracts.contract_type not in ('gp_client_agreement', 'hris_service_agreement', 'commission')
        and base_employment_terms.rn = 1
),

/*
    CTEs with transformation
 */

/* DEFINING THE MOST RECENT RECORD FOR ALL CONTRACTS */
hris_employments as ( --CTE with only one row per contract
    select
        b_he.hris_employment_id,
        b_he.hris_profile_id,
        b_he.contract_oid,
        b_he.team_id,
        b_he.client_legal_entity_id,
        coalesce(b_he.job_title, es.job_title) as job_title,
        b_he.seniority_level,
        b_he.hiring_status,
        b_he.name,
        b_he.state,
        b_he.country,
        coalesce(b_et.scope, b_ws.scope, es.scope) as scope,
        coalesce(b_heor.compensation_scale, b_he.compensation_scale, es.compensation_scale) as compensation_scale, --getting scale for eor_hourly from time_tracking
        coalesce(b_he.compensation_currency, es.compensation_currency) as compensation_currency,
        coalesce(b_heor.compensation_rate, b_he.compensation_rate, es.compensation_rate) as compensation_rate, --getting rate for eor_hourly from time_tracking
        b_he.is_primary,
        b_he.start_date,
        b_he.expected_end_date,
        b_he.hris_compensation_created_at,
        b_ws.payment_cycle_scale,
        b_ws.work_statement_id,
        b_et.employment_terms_id,
        coalesce(
            b_et.employment_term_effective_date,
            b_ws.employment_term_effective_date,
            b_he.hris_compensation_created_at::date,
            es.effective_date
        )
            as employment_term_effective_date,
        'active' as employment_term_status,
        b_et.department,
        b_et.division
    from base_hris_employments as b_he
        left join base_work_statements as b_ws
            on
                b_he.contract_oid = b_ws.contract_oid
                and b_ws.employment_term_status = 'active'
        left join base_employment_terms as b_et
            on
                b_he.contract_oid = b_et.contract_oid
                and b_et.rn = 1
        left join base_hourly_eor as b_heor
            on b_he.contract_oid = b_heor.contract_oid
        left join eor_sow as es
            on
                b_he.contract_oid = es.contract_oid
                and es.status = 'active'
),

missing_eor_contracts as (
    select
        es.contract_oid,
        es.job_title,
        es.compensation_rate,
        es.compensation_scale,
        es.compensation_currency,
        es.effective_date,
        es.status,
        es.scope,
        et.department,
        et.division
    from eor_sow as es
        left join hris_employments as et
            on es.contract_oid = et.contract_oid
        left join missing_contracts as mc
            on es.contract_oid = mc.contract_oid
    where
        es.status = 'active'
        and et.contract_oid is null
        /* part of missing eor contracts is captured in CTE "missing contracts" */
        and mc.contract_oid is null
),

/* ALL EMPLOYMENT TERMS FOR EACH CONTRACT TYPE, EXCEPT HRIS
    AND MISSING CONTRACTS
*/
all_employment_terms as (
    select --actual term for all contracts from source hris_employment
        contract_oid,
        employment_terms_id,
        work_statement_id,
        job_title,
        compensation_rate,
        compensation_scale,
        compensation_currency,
        employment_term_effective_date,
        employment_term_status,
        scope,
        department,
        division,
        null as employee_type
    from hris_employments

    union all

    select --historical term for eor, gp and peo from source employment_terms
        contract_oid,
        employment_terms_id,
        null as work_statement_id,
        job_title,
        compensation_rate,
        compensation_scale,
        compensation_currency,
        employment_term_effective_date,
        employment_term_status,
        scope,
        department,
        division,
        employee_type
    from base_employment_terms
    where employment_term_status != 'active'

    union all

    select --historical term for ic from work_statements
        contract_oid,
        null as employment_terms_id,
        work_statement_id,
        job_title,
        compensation_rate,
        compensation_scale,
        compensation_currency,
        employment_term_effective_date,
        employment_term_status,
        scope,
        null as department,
        null as division,
        null as employee_type
    from base_work_statements
    where
        contract_type_main = 'ic'
        and employment_term_status != 'active'

    union all

    select -- cte to get values for missing contracts in hris_employments (mainly cancelled contracts)
        contract_oid,
        employment_terms_id,
        null as work_statement_id,
        job_title,
        compensation_rate,
        compensation_scale,
        compensation_currency,
        employment_term_effective_date,
        employment_term_status,
        scope,
        department,
        division,
        null as employee_type
    from missing_contracts

    union all

    select -- cte to get values for missing EOR contracts in hris_employments (mainly CANCELLED and REJECTED contracts)
        contract_oid,
        null as employment_terms_id,
        null as work_statement_id,
        job_title,
        compensation_rate,
        compensation_scale,
        compensation_currency,
        effective_date as employment_term_effective_date,
        status as employment_term_status,
        scope,
        department,
        division,
        null as employee_type
    from missing_eor_contracts
),

employment_terms as (
    select
        -- UNION DIMENSIONS
        aet.contract_oid,
        aet.employment_terms_id,
        aet.work_statement_id,
        aet.compensation_rate,
        aet.compensation_scale,
        aet.compensation_currency,
        aet.employment_term_effective_date,
        aet.employment_term_status,
        aet.scope,

        -- HRIS EMPLOYMENT TERMS DIMENSIONS
        he.hris_employment_id,
        he.hris_profile_id,
        he.team_id,
        he.client_legal_entity_id,
        aet.job_title,
        he.seniority_level,
        he.hiring_status,
        he.name,
        he.state,
        he.country,
        he.is_primary,
        he.start_date,
        he.expected_end_date,
        he.payment_cycle_scale,
        he.hris_employment_id is null as is_missing_contract,
        he.department,
        he.division,
        aet.employee_type,

        -- CONTRACTS DIMENSIONS
        c.contract_id,
        c.contract_type,
        c.contract_type_main,
        c.actual_end_date,
        c.contract_status,

        -- UK
        {{ dbt_utils.generate_surrogate_key(['he.hris_employment_id', 'aet.employment_terms_id', 'aet.work_statement_id', 'aet.contract_oid']) }}
            as unique_key

    from all_employment_terms as aet
        inner join contracts as c
            on aet.contract_oid = c.contract_oid
        left join hris_employments as he
            on aet.contract_oid = he.contract_oid
),

/*
    CTEs for annualized compensation/salary in local currency
 */

non_eor_annualized_comp as ( -- hourly EOR contracts have annual comp in public.hris_employments
    select
        unique_key,
        contract_type,
        case
            when contract_type in ('payg_milestones', 'payg_tasks') then null --removing PAYG variable contracts from logic
            when (compensation_scale = 'biweekly' or compensation_scale = 'semimonthly') then round(52.143 / 2 * compensation_rate, 2) --1y= 52.143 weeks x 2
            when compensation_scale = 'daily' then round(260 * compensation_rate, 2) --1y= 260 working days excluding public holidays
            when compensation_scale = 'monthly' then round(12 * compensation_rate, 2) --1y= 12 months
            when compensation_scale = 'weekly' then round(52.143 * compensation_rate, 2) --1y= 52.143 weeks
            when compensation_scale = 'annual' then compensation_rate
            when contract_type = 'ongoing_time_based'
                then --ongoing_time_based contract type has a fixed rate based in payment_frequency instead of the compensation_scale
                    case
                        when (payment_cycle_scale = 'biweekly' or payment_cycle_scale = 'semimonthly')
                            then round(52.143 / 2 * compensation_rate, 2)
                        when payment_cycle_scale = 'monthly'
                            then round(12 * compensation_rate, 2)
                    end
            when compensation_scale = 'hourly' and contract_type = 'pay_as_you_go_time_based'
                then round(5 * 8 * 52.143 * compensation_rate, 2) --defined with salary insights team to fix the value to be 5days*8hours*52.143weeks of work per year
        end as annualized_compensation_estimated

    from employment_terms
    where concat(contract_type_main, '-', coalesce(compensation_scale, '')) != 'eor-hourly'
),

hourly_eor_annualized_comp as (
    select
        employment_terms.unique_key,
        employment_terms.contract_type,
        coalesce(base_hris_employments.compensation_rate, eor_sow.compensation_rate) as annualized_compensation_estimated
    from employment_terms
        left join base_hris_employments
            on employment_terms.hris_employment_id = base_hris_employments.hris_employment_id
        left join eor_sow
            on employment_terms.contract_oid = eor_sow.contract_oid
    where
        employment_terms.contract_type_main = 'eor'
        and employment_terms.compensation_scale = 'hourly'
        and eor_sow.status = 'active'
),

union_annualized_comp as (
    select *
    from non_eor_annualized_comp
    union all
    select *
    from hourly_eor_annualized_comp
),

compensation_local as (
    select distinct
        e.unique_key,
        e.contract_type,
        round(e.compensation_rate, 2) as compensation_rate,
        round(a.annualized_compensation_estimated, 2) as annualized_compensation_estimated

    from employment_terms as e
        left join union_annualized_comp as a
            on e.unique_key = a.unique_key
),

employment_terms_consolidated as (
    select
        -- IDs
        employment_terms.unique_key,
        employment_terms.hris_employment_id,
        employment_terms.hris_profile_id,
        employment_terms.employment_terms_id,
        employment_terms.work_statement_id,
        employment_terms.contract_id,
        employment_terms.contract_oid,
        employment_terms.client_legal_entity_id,
        employment_terms.team_id,

        -- Strings
        employment_terms.contract_type,
        employment_terms.contract_type_main,
        employment_terms.hiring_status,
        employment_terms.contract_status,
        employment_terms.employment_term_status,
        employment_terms.name,
        employment_terms.job_title,
        employment_terms.seniority_level,
        employment_terms.scope,
        employment_terms.state,
        employment_terms.country,
        employment_terms.compensation_scale,
        employment_terms.payment_cycle_scale,
        employment_terms.compensation_currency,
        employment_terms.department,
        employment_terms.division,
        employment_terms.employee_type,

        -- Numerics
        compensation.compensation_rate,
        compensation.annualized_compensation_estimated,

        -- Booleans
        coalesce(employment_terms.is_primary, false) as is_primary,
        coalesce(employment_terms.compensation_scale = 'hourly', false) as is_hourly_compensation,
        iff(employment_terms.employment_term_status = 'active', true, false) as is_active_employment_term,
        employment_terms.is_missing_contract,

        -- Dates
        employment_terms.start_date,
        employment_terms.expected_end_date,
        employment_terms.actual_end_date,
        coalesce(employment_terms.actual_end_date, employment_terms.expected_end_date) as end_date,
        employment_terms.employment_term_effective_date

    from employment_terms
        left join compensation_local as compensation
            on employment_terms.unique_key = compensation.unique_key
),

employment_term_base as (
    select
        contract_id,
        contract_oid,
        work_statement_id,
        hris_employment_id,
        hris_profile_id,
        client_legal_entity_id,
        team_id,
        contract_type,
        contract_type_main,
        contract_status,
        hiring_status,
        name,
        job_title,
        seniority_level,
        scope,
        country,
        state,
        department,
        division,
        employee_type,
        employment_term_status,
        is_active_employment_term,
        is_hourly_compensation,
        is_primary,
        compensation_currency,
        compensation_scale,
        compensation_rate,
        annualized_compensation_estimated,
        start_date,
        expected_end_date,
        actual_end_date,
        end_date,
        min(employment_term_effective_date) as effective_from
    from employment_terms_consolidated
    group by all
    qualify row_number() over (partition by contract_id, effective_from order by is_active_employment_term desc) = 1
),

hris_profiles as (

    select
        hp.hris_profile_id,
        hp.hris_profile_oid,
        hp.organization_id,
        org.organization_uuid,
        hp.user_id,
        hp.worker_id
    from {{ ref('stg_deel_public_stream__hris_profiles') }} as hp
        left join {{ ref('stg_deel_public_stream__organizations') }} as org
            on hp.organization_id = org.organization_id
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['base.contract_id', 'base.effective_from']) }} as unique_key,
        base.contract_id,
        base.contract_oid,
        base.hris_employment_id,
        base.work_statement_id,
        hp.hris_profile_oid as deel_people_id,
        teams.public_id as group_id,
        base.client_legal_entity_id as legal_entity_id,
        hp.user_id,
        hp.organization_id,
        hp.organization_uuid,
        hp.worker_id,
        base.contract_type,
        base.contract_type_main,
        base.hiring_status as worker_status,
        base.contract_status,
        base.employment_term_status,
        base.is_primary,
        base.name as contract_name,
        base.job_title,
        base.seniority_level,
        base.scope as contract_scope,
        base.country as contract_country,
        base.state as contract_state,
        base.department as payroll_department,
        base.division as payroll_division,
        base.employee_type,
        base.is_active_employment_term,
        base.is_hourly_compensation,
        base.compensation_currency,
        base.compensation_scale,
        base.compensation_rate,
        base.annualized_compensation_estimated,
        base.start_date,
        base.expected_end_date,
        base.actual_end_date,
        base.end_date,
        base.effective_from,
        case
            when base.is_active_employment_term then null
            else
                lag(base.effective_from) over (partition by base.contract_id order by base.effective_from desc) - interval '1 day'
        end as effective_to
    from employment_term_base as base
        left join hris_profiles as hp
            on base.hris_profile_id = hp.hris_profile_id
        left join {{ ref('stg_deel_public_stream__teams') }} as teams
            on base.team_id = teams.team_id
)

select *
from final
where organization_id is not null
