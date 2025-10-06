-- fact_deel_all_contracts.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'employees',
    tags = ['people'],
    )
}}

with

employment_terms as (
    select
        contract_oid,
        work_statement_id,
        deel_people_id,
        legal_entity_id,
        worker_id,
        worker_status,
        employment_term_status,
        contract_status,
        is_primary,
        contract_type_main,
        job_title,
        seniority_level,
        contract_country as contract_country_code,
        is_active_employment_term,
        compensation_scale,
        compensation_currency,
        compensation_rate,
        annualized_compensation_estimated,
        start_date as contract_start_date,
        expected_end_date::date as expected_end_date,
        coalesce(actual_end_date, end_date::date) as end_date,
        effective_from::date as effective_from,
        effective_to::date as effective_to
    from {{ source('int_people', 'ddd_int_employment_terms') }}
    where organization_id = 3536

),

variable_compensation_base as ( -- CTE to build variable compensation base for Deelers, includes all var comp types
    select
        coalesce(c1.contract_oid, c2.contract_oid) as contract_oid,
        vcws.work_statement_id,
        case when cvc.title = 'Commison' then 'Commission' else cvc.title end as title,
        cvc.type,
        cvc.frequency,
        cvc.compensation_amount,
        cvc.effective_date,
        cvc.currency
    from {{ ref('stg_deel_public__contract_variable_compensations') }} as cvc
        left join {{ ref('stg_deel_public__variable_compensations_contracts') }} as vcc
            on cvc.variable_compensation_id = vcc.variable_compensation_id
        left join {{ ref('stg_deel_public__contract') }} as c1
            on vcc.contract_id = c1.contract_id
        left join {{ ref('stg_deel_public__hris_profiles') }} as hp1
            on c1.hris_profile_id = hp1.hris_profile_id

        left join {{ ref('stg_deel_public__variable_compensations_work_statements') }} as vcws
            on cvc.variable_compensation_id = vcws.variable_compensation_id
        left join {{ ref('stg_deel_public__work_statements') }} as ws
            on vcws.work_statement_id = ws.work_statement_id
        left join {{ ref('stg_deel_public__contract') }} as c2
            on ws.contract_id = c2.contract_id
        left join {{ ref('stg_deel_public__hris_profiles') }} as hp2
            on c2.hris_profile_id = hp2.hris_profile_id
    where (hp1.organization_id = 3536 or hp2.organization_id = 3536) and lower(cvc.status) = 'active'

    union all

    select
        c.contract_oid,
        null as work_statement_id,
        vc.title,
        vc.type,
        vc.timeline as frequency,
        vc.amount as compensation_amount,
        vc.effective_date,
        c.currency
    from
        {{ ref('stg_deel_eor_experience__variable_compensations') }} as vc
        left join {{ ref('int_eor_sow') }} as e_sow on vc.eor_sow_id = e_sow.eor_sow_id
        left join {{ ref('dim_eor_contracts') }} as e_con on e_sow.eor_contract_id = e_con.eor_contract_id
        left join {{ ref('stg_deel_public__contract') }} as c on e_con.contract_id = c.contract_id
        left join {{ ref('stg_deel_public__hris_profiles') }} as hp on c.hris_profile_id = hp.hris_profile_id
    where hp.organization_id = 3536 and lower(e_sow.status) = 'active'
),

bonuses as ( -- CTE to extract out just Bonuses from variable compensation base and apply transformations
    select
        vcb.contract_oid,
        vcb.work_statement_id,
        vcb.frequency,
        vcb.compensation_amount as target_bonus_amount,
        case
            when lower(vcb.frequency) = 'quarterly' then vcb.compensation_amount * 4
            else vcb.compensation_amount
        end as target_bonus_annual_amount,
        vcb.currency,
        round(target_bonus_annual_amount / fx_t.fx_rate, 2) as target_bonus_annual_amount_estimated_usd,
        vcb.effective_date
    from variable_compensation_base as vcb
        left join {{ ref('int_forex') }} as fx_t
            on vcb.currency = fx_t.to_currency and vcb.effective_date = fx_t.conversion_date
    where
        lower(vcb.title) = 'bonus'
        and lower(fx_t.from_currency) = 'usd'
    qualify row_number() over (partition by vcb.contract_oid, vcb.work_statement_id order by vcb.effective_date desc) = 1
),

commissions as ( -- CTE to extract out just Commissions from variable compensation base and apply transformations
    select
        vcb.contract_oid,
        vcb.work_statement_id,
        vcb.frequency,
        vcb.compensation_amount as target_commission_amount,
        vcb.currency,
        round(target_commission_amount / fx_t.fx_rate, 2) as target_commission_amount_estimated_usd,
        vcb.effective_date
    from variable_compensation_base as vcb
        left join {{ ref('int_forex') }} as fx_t
            on vcb.currency = fx_t.to_currency and vcb.effective_date = fx_t.conversion_date
    where
        (lower(vcb.title) = 'commission' or lower(vcb.title) = 'commissions')
        and lower(fx_t.from_currency) = 'usd'
    qualify row_number() over (partition by vcb.contract_oid, vcb.work_statement_id order by vcb.effective_date desc) = 1
),

countries as ( -- Get informations about country codes and their region and tier
    select
        alpha_2 as country_code,
        case
            when webflow_name = 'The United States of America' then 'United States'
            else trim(webflow_name)
        end
            as country_name,
        deel_region,
        sub_region,
        region_tier
    from {{ ref('dim_country') }}
),

country_tiers as (
    select * from
        {{ ref('dim_country_tiers') }}
),

job_profiles as (
    select
        et.contract_oid,
        et.work_statement_id,
        et.effective_from,
        max(coalesce(cr.job_profile, ljp.job_profile)) as job_profile,
        max(cr.job_level) as job_level
    from employment_terms as et
        left join countries as coc
            on et.contract_country_code = coc.country_code
        left join country_tiers as ct
            on coc.country_name = ct.country
        left join {{ ref('dim_compensation_ranges') }} as cr
            on
                ct.tier = cr.country_tier
                and et.job_title = cr.job_title
        left join {{ ref('dim_legacy_job_profiles') }} as ljp
            on et.job_title = ljp.legacy_job_title
    group by all
),

workers_info as (
    select
        worker_id,
        preferred_full_name as preferred_name,
        work_email
    from
        {{ source('ddd_people', 'dim_workers_source') }}
    where organization_id = 'a791b0d2-a87a-4e81-89c8-36908f7bd193'
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key (['et.contract_oid', 'et.effective_from']) }} as unique_key,
        et.contract_oid,
        et.work_statement_id,
        et.deel_people_id,
        et.legal_entity_id,
        et.worker_id,
        wi.preferred_name,
        wi.work_email,
        et.worker_status as detailed_status,
        case
            when et.contract_start_date > current_date then 'future start'
            when et.contract_start_date <= current_date and coalesce(et.end_date > current_date, true) then 'active'
            else 'terminated'
        end as worker_status,
        et.contract_status,
        et.employment_term_status,
        et.is_primary,
        et.contract_type_main,
        et.job_title,
        jp.job_profile,
        jp.job_level,
        et.seniority_level,
        et.contract_country_code,
        coc.country_name as contract_country,
        le.name as legal_entity_name,
        le.legal_entity_country,
        et.is_active_employment_term,
        et.compensation_scale,
        et.compensation_currency,
        et.compensation_rate,
        et.annualized_compensation_estimated,
        div0(et.annualized_compensation_estimated, f.fx_rate) as annualized_compensation_estimated_usd,
        c.target_commission_amount as on_target_commission,
        c.target_commission_amount_estimated_usd,
        b.target_bonus_amount,
        b.target_bonus_annual_amount_estimated_usd,
        et.contract_start_date,
        et.expected_end_date::date as expected_end_date,
        et.end_date,
        et.effective_from::date as effective_from,
        et.effective_to::date as effective_to,
        row_number() over (partition by et.contract_oid order by coalesce(et.effective_from, current_date) desc) = 1 as is_last_amendment,
        lead(contract_country) over (partition by et.worker_id order by et.contract_start_date desc) as previous_contract_country,
        coalesce(previous_contract_country != contract_country, false) as has_contract_country_changed,
        lead(et.contract_type_main) over (partition by et.worker_id order by et.contract_start_date desc) as previous_contract_type_main,
        coalesce(previous_contract_type_main != et.contract_type_main, false) as has_contract_type_main_changed

    from employment_terms as et
        left join job_profiles as jp
            on
                et.contract_oid = jp.contract_oid
                and et.effective_from = jp.effective_from
        left join commissions as c
            on
                et.contract_oid = c.contract_oid
                and coalesce(et.work_statement_id, 1) = coalesce(c.work_statement_id, 1) -- joins on work statement id, where this is not null, otherwise 1=1
        left join bonuses as b
            on
                et.contract_oid = b.contract_oid
                and coalesce(et.work_statement_id, 1) = coalesce(b.work_statement_id, 1) -- joins on work statement id, where this is not null, otherwise 1=1
        left join {{ ref('stg_deel_public__legal_entities') }} as le
            on et.legal_entity_id = le.legal_entity_id
        left join {{ ref('int_forex') }} as f
            on
                et.compensation_currency = f.to_currency
                and et.effective_from::date = f.conversion_date
        left join workers_info as wi
            on et.worker_id = wi.worker_id
        left join countries as coc
            on et.contract_country_code = coc.country_code
)

select *
from final
