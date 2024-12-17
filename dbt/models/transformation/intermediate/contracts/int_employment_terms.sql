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
with contracts as (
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
    qualify row_number() over (partition by s_he.contract_oid order by collate(s_hc.hris_compensation_id, 'en_US-trim') asc) = 1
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
        -- in case all of the fields are still equal (it can happen) we take the first id of the employment terms
        row_number() over (
            partition by s_e.employment_id
            order by s_et.created_at desc, employment_term_status asc, s_et.rate desc, s_et.employment_terms_id asc
        ) as rn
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
    from {{ ref('stg_deel_public__work_statements') }} as i_ws
        left join contracts as c
            on i_ws.contract_id = c.contract_id
    qualify row_number() over (partition by i_ws.contract_id, i_ws.status order by i_ws.created_at desc, i_ws.work_statement_id desc) = 1
    -- this filter is for pipeline bug on 10-07-2024 due to two work statements for contractid (1183950) being active at the same time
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
    from {{ ref('stg_deel_public_eor__eor_sow') }} as es
        inner join {{ ref('stg_deel_public__eor_contracts') }} as ec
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
        coalesce(b_he.job_title, es.job_title) as job_title,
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
        es.scope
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
        scope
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

/*
    CTEs for compensation/salary in USD
 */

compensation_local_and_usd as (
    select distinct
        e.unique_key,
        e.contract_type,
        round(e.compensation_rate, 2) as compensation_rate,
        round(e.compensation_rate / fx_t.fx_rate, 2) as compensation_rate_usd,
        round(a.annualized_compensation_estimated, 2) as annualized_compensation_estimated,
        round(a.annualized_compensation_estimated / fx_t.fx_rate, 2) as annualized_compensation_estimated_usd

    from employment_terms as e
        left join union_annualized_comp as a
            on e.unique_key = a.unique_key
        left join {{ ref('int_forex') }} as fx_t
            on
                current_date() = fx_t.conversion_date
                and e.compensation_currency = fx_t.to_currency
),

/*
    CTEs to add annualized earnings for each contract in local currency and USD.
    Annualized earnings is the same as annualized compensation for non-PAYG contracts;
    For PAYG contracts, annualized earnings is defined based in the average of last 3 invoices.
    Annualized earnings was created to estimate the annual compensation for PAYG based in invoice and compare with the value based in their rates
 */

invoices as (
    {{ dbt_utils.union_relations([
        ref('int_child_invoices'),
        ref('int_payment_statements')
    ]) }}
),

base_invoices as (
    select
        invoice_id,
        contract_id,
        status,
        paid_at,
        amount,
        amount_usd,
        type
    from invoices
    where status = 'paid'
),

last_paid_invoice as (
    select
        contract_id,
        max(paid_at) as last_invoice_paid_at
    from base_invoices
    group by contract_id
),

avg_invoices as (
    select
        i.contract_id,
        sum(i.amount) / 3 as avg_paid_invoice,
        sum(i.amount_usd) / 3 as avg_paid_invoice_usd
    from base_invoices as i
        inner join last_paid_invoice as lpi
            on i.contract_id = lpi.contract_id
        left join contracts as c
            on i.contract_id = c.contract_id
    where
        c.contract_type in ('payg_tasks', 'payg_milestones', 'pay_as_you_go_time_based')
        -- PAYMENT invoice type is the invoice to pay the PAYG contracts
        and i.type = 'PAYMENT'
        -- getting all paid invoices in the last 3 months from the last paid invoice for each contract
        and date_trunc(month, i.paid_at) between date_trunc(month, lpi.last_invoice_paid_at)
        - interval '2 MONTH' and date_trunc(month, lpi.last_invoice_paid_at)
    group by i.contract_id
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
        cjc.job_title_clean,
        cjc.job_title_clean_grouped,
        cjc.seniority_level_clean,
        employment_terms.scope,
        employment_terms.state,
        employment_terms.country,
        employment_terms.compensation_scale,
        employment_terms.payment_cycle_scale,
        employment_terms.compensation_currency,

        -- Numerics
        compensation.compensation_rate,
        compensation.annualized_compensation_estimated,
        compensation.compensation_rate_usd,
        compensation.annualized_compensation_estimated_usd,
        /* Annual earnings will be the annual compensation for non-PAYG contracts */
        round(coalesce(avg_invoices.avg_paid_invoice * 12, compensation.annualized_compensation_estimated), 2) as annualized_earnings,
        round(coalesce(avg_invoices.avg_paid_invoice_usd * 12, compensation.annualized_compensation_estimated_usd), 2) as annualized_earnings_usd,

        -- Booleans
        coalesce(employment_terms.is_primary, false) as is_primary,
        coalesce(employment_terms.compensation_scale = 'hourly', false) as is_hourly_compensation,
        iff(employment_terms.employment_term_status = 'active', true, false) as is_active_employment_term,
        employment_terms.is_missing_contract,
        cjc.is_seniority_level_reliable,
        cjc.is_seniority_level_extracted,
        cjc.is_job_title_extracted,

        -- Dates
        employment_terms.start_date,
        employment_terms.expected_end_date,
        employment_terms.actual_end_date,
        coalesce(employment_terms.actual_end_date, employment_terms.expected_end_date) as end_date,
        employment_terms.employment_term_effective_date

    from employment_terms
        left join compensation_local_and_usd as compensation
            on employment_terms.unique_key = compensation.unique_key
        left join avg_invoices
            on employment_terms.contract_id = avg_invoices.contract_id
        left join {{ ref('stg_deel_public__legal_entities') }} as le
            on employment_terms.client_legal_entity_id = le.legal_entity_id
        left join {{ ref('stg_dbt_machine_learning__contract_jobtitle_cleaned') }} as cjc
            on employment_terms.unique_key = cjc.unique_key
)

select *
from final
