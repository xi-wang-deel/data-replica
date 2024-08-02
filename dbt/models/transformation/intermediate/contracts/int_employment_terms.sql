-- int_employment_terms.sql

{{
 config(
   materialized = 'table',
   unique_key = 'unique_key',
   schema = 'contracts',
   tags = ['hourly']
 )
}}

/*
    CTEs with data sources
 */

/* MAIN SOURCE WITH ACTIVE EMPLOYMENT TERM FOR ALL CONTRACTS: HRIS, PEO, GP, IC AND EOR */
with base_hris_employments as ( --one row per contract / hris_employment_id
    select
        s_he.hris_employment_id,
        s_he.hris_profile_id,
        s_he.contract_oid,
        s_he.team_id,
        s_he.client_legal_entity_id,
        s_he.job_title,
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
    from {{ ref('stg_deel_public__hris_employments') }} as s_he
        left join {{ ref('stg_deel_public__hris_compensations') }} as s_hc
            on s_he.hris_employment_id = s_hc.hris_employment_id
),

contracts as (
    select
        contract_oid,
        contract_id,
        status as contract_status,
        hris_profile_id,
        contract_type_main,
        contract_type,
        completion_date::date as completion_date,
        completed_at::date as actual_end_date
    from {{ ref('stg_deel_public__contract') }}
),

/* ALL EMPLOYMENT TERMS FOR EOR, GP AND PEO */
base_employment_terms as ( --could have multiples rows per contract
    select
        s_et.employment_terms_id,
        s_e.contract_oid,
        lower(s_et.status) as employment_term_status,
        s_et.job_title,
        s_et.scope,
        s_et.scale as compensation_scale,
        s_et.pay_currency as compensation_currency,
        s_et.rate as compensation_rate,
        s_et.effective_date as employment_term_effective_date,
        -- some contracts have the same created_at, fivetran_synced_at and status. Need to order by multiples fields
        row_number() over (partition by s_e.employment_id order by s_et.created_at desc, employment_term_status asc, s_et.rate desc) as rn
    from {{ ref('stg_deel_employment__employments') }} as s_e
        left join {{ ref('stg_deel_employment__employment_terms') }} as s_et
            on s_e.employment_id = s_et.employment_id
),

/* ALL WORK STATEMENT TERMS FOR ALL CONTRACT TYPES, EXCEPT HRIS */
base_work_statements as ( --could have multiples rows per contract
    select
        i_ws.work_statement_id::string as work_statement_id,
        i_ws.contract_id,
        c.contract_oid,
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
    from {{ ref('int_work_statements') }} as i_ws
        left join contracts as c
            on i_ws.contract_id = c.contract_id
),

base_hourly_eor as ( --to be fix scale and rate for HOURLY EOR contracts
    select
        contract_oid,
        contract_hourly_rate as compensation_rate,
        'hourly' as compensation_scale
    from {{ ref('stg_deel_time_tracking__contracts') }}
    where
        contract_type = 'EOR'
        and is_hourly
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
        base_employment_terms.employment_term_status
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
        b_he.job_title,
        b_he.hiring_status,
        b_he.name,
        b_he.state,
        b_he.country,
        coalesce(b_et.scope, b_ws.scope) as scope,
        coalesce(b_heor.compensation_scale, b_he.compensation_scale) as compensation_scale, --getting scale for eor_hourly from time_tracking
        b_he.compensation_currency,
        coalesce(b_heor.compensation_rate, b_he.compensation_rate) as compensation_rate, --getting rate for eor_hourly from time_tracking
        b_he.is_primary,
        b_he.start_date,
        b_he.expected_end_date,
        b_he.hris_compensation_created_at,
        b_ws.payment_cycle_scale,
        b_ws.work_statement_id,
        b_et.employment_terms_id,
        coalesce(b_et.employment_term_effective_date, b_ws.employment_term_effective_date, b_he.hris_compensation_created_at::date)
            as employment_term_effective_date,
        'active' as employment_term_status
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
        scope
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
        scope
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
        scope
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
        scope
    from missing_contracts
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
        he.hiring_status,
        he.name,
        he.state,
        he.country,
        he.is_primary,
        he.start_date,
        he.expected_end_date,
        he.payment_cycle_scale,
        he.hris_employment_id is null as is_missing_contract,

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
    CTEs for annualized compensation/salary in local
 */

annualized_comp as ( -- hourly EOR contracts have annual comp in public.hris_employments
    select
        unique_key,
        case
            when (compensation_scale = 'biweekly' or compensation_scale = 'semimonthly') then round(52.143 / 2 * compensation_rate, 2) --1y= 52.143 weeks x 2
            when compensation_scale = 'daily' then round(260 * compensation_rate, 2) --1y= 260 working days excluding public holidays
            when compensation_scale = 'monthly' then round(12 * compensation_rate, 2) --1y= 12 months
            when compensation_scale = 'weekly' then round(52.143 * compensation_rate, 2) --1y= 52.143 weeks
            when compensation_scale = 'annual' then compensation_rate
            when compensation_scale = 'hourly' and contract_type = 'ongoing_time_based' --ongoing_time_based contract type has a fixed rate based in payment_frequency instead of the compensation_scale
                then
                    case
                        when (payment_cycle_scale = 'biweekly' or payment_cycle_scale = 'semimonthly') then round(52.143 * 2 * compensation_rate, 2)
                        when payment_cycle_scale = 'monthly' then round(12 * compensation_rate, 2)
                    end --custom scale
        end as annualized_compensation_estimated

    from employment_terms
    where concat(contract_type_main, '-', compensation_scale) != 'eor-hourly'
),

hourly_eor_annualized_comp as (
    select
        employment_terms.unique_key,
        base_hris_employments.compensation_rate as annualized_compensation_estimated
    from employment_terms
        left join base_hris_employments
            on employment_terms.hris_employment_id = base_hris_employments.hris_employment_id
    where
        employment_terms.contract_type_main = 'eor'
        and employment_terms.compensation_scale = 'hourly'
),

union_annualized_comp as (
    select *
    from annualized_comp
    union all
    select *
    from hourly_eor_annualized_comp
),

/*
    CTEs for compensation/salary in USD
 */

usd_comp as (
    select
        e.unique_key,
        round(e.compensation_rate / fx_t.fx_rate, 2) as compensation_rate_usd,
        round(a.annualized_compensation_estimated / fx_t.fx_rate, 2) as annualized_compensation_estimated_usd

    from employment_terms as e
        left join union_annualized_comp as a
            on e.unique_key = a.unique_key
        left join {{ ref('int_forex') }} as fx_t
            on
                current_date() = fx_t.conversion_date
                and e.compensation_currency = fx_t.to_currency
),

final as (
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
        le.organization_id,

        -- Strings
        employment_terms.contract_type,
        employment_terms.contract_type_main,
        employment_terms.hiring_status,
        employment_terms.contract_status,
        employment_terms.employment_term_status,
        employment_terms.name,
        employment_terms.job_title,
        {{ generate_job_title_group('employment_terms.job_title') }} as job_title_group, -- field used by AI team
        employment_terms.scope,
        employment_terms.state,
        employment_terms.country,
        employment_terms.compensation_scale,
        employment_terms.payment_cycle_scale,
        employment_terms.compensation_currency,

        -- Numerics
        employment_terms.compensation_rate,
        ac.annualized_compensation_estimated,
        usd_comp.compensation_rate_usd,
        usd_comp.annualized_compensation_estimated_usd,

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
        left join union_annualized_comp as ac
            on employment_terms.unique_key = ac.unique_key
        left join usd_comp
            on employment_terms.unique_key = usd_comp.unique_key
        left join {{ ref('stg_deel_public__legal_entities') }} as le
            on employment_terms.client_legal_entity_id = le.legal_entity_id
)

select *
from final
