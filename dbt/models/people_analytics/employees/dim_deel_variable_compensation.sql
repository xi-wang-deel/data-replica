-- dim_deel_variable_compensation.sql 

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'employees',
    tags = ['people'],
    )
}}

with
last_currency_exchange_rates as ( -- Getting the most recent exchange rate of every currency
    select * from {{ ref('int_forex') }}
    qualify row_number() over (partition by to_currency order by conversion_date desc) = 1
),

variable_compensation_base as ( -- CTE to build variable compensation base for Deelers, includes all var comp types
    select
        cvc.variable_compensation_id,
        coalesce(hp1.hris_profile_id, hp2.hris_profile_id) as hris_profile_id,
        coalesce(c1.contract_oid, c2.contract_oid) as contract_oid,
        vcws.work_statement_id,
        case when lower(cvc.title) like any ('%commi%', '%comi%') then 'Commission' else cvc.title end as title,
        cvc.type,
        cvc.frequency,
        cvc.compensation_amount,
        cvc.effective_date,
        cvc.currency,
        cvc.status,
        cvc.updated_at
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
    where hp1.organization_id = 3536 or hp2.organization_id = 3536

    union all

    select
        vc.variable_compensation_id,
        c.hris_profile_id,
        c.contract_oid,
        null as work_statement_id,
        vc.title,
        vc.type,
        vc.timeline as frequency,
        vc.amount as compensation_amount,
        vc.effective_date,
        c.currency,
        e_sow.status, -- the vc status is determined by the SOW status
        vc.updated_at
    from
        {{ ref('stg_deel_eor_experience__variable_compensations') }} as vc
        left join {{ ref('int_eor_sow') }} as e_sow on vc.eor_sow_id = e_sow.eor_sow_id
        left join {{ ref('dim_eor_contracts') }} as e_con on e_sow.eor_contract_id = e_con.eor_contract_id
        left join {{ ref('stg_deel_public__contract') }} as c on e_con.contract_id = c.contract_id
        left join {{ ref('stg_deel_public__hris_profiles') }} as hp on c.hris_profile_id = hp.hris_profile_id
    where hp.organization_id = 3536
),

last_variable_compensation as ( -- As we don't have an 'inactive' status for bonus and commissions and a worker can just have one of them at time, we need to get the last entry
    select
        b.*,
        case
            when
                cs.contract_category = 'independent_contractor'
                and lower(b.status) = 'active'
                and coalesce(et.employment_term_status, '') not in ('', 'outdated')
                then true
            when cs.contract_category = 'global_payroll' and cs.status in ('in_progress', 'completed', 'onboarded') then true
            when cs.contract_category in ('eor', 'hris_direct_employee') and lower(b.status) = 'active' then true
        end as contract_types_conditions

    from variable_compensation_base as b
        left join {{ source('int_people', 'ddd_int_employment_terms') }} as et
            on b.work_statement_id = et.work_statement_id
        left join {{ source('ddd_people', 'dim_worker_contracts_source') }} as cs
            on b.contract_oid = cs.contract_id
    where
        lower(b.title) like any ('%bonus%', '%commission%')
        and contract_types_conditions
        and cs.organization_id = 'a791b0d2-a87a-4e81-89c8-36908f7bd193'
    -- This will retrieve all the variable compensation where their status is active and the associated employment term is not outdated
    -- or when the variable compensation is pending but the employment term is already active
    qualify row_number() over (partition by b.contract_oid order by b.effective_date desc, b.updated_at desc) = 1
),

bonuses as ( -- CTE to extract out just Bonuses from variable compensation base and apply transformations
    select
        vcb.variable_compensation_id,
        vcb.hris_profile_id,
        vcb.contract_oid,
        vcb.work_statement_id,
        vcb.frequency,
        vcb.status,
        vcb.type,
        vcb.compensation_amount as target_bonus_amount,
        case
            when lower(vcb.frequency) = 'quarterly' then vcb.compensation_amount * 4
            else vcb.compensation_amount
        end as target_bonus_annual_amount,
        vcb.currency,
        round(target_bonus_annual_amount / fx_t.fx_rate, 2) as target_bonus_annual_amount_estimated_usd,
        vcb.effective_date,
        vcb.updated_at
    from last_variable_compensation as vcb
        left join last_currency_exchange_rates as fx_t
            on vcb.currency = fx_t.to_currency
    where lower(vcb.title) like '%bonus%' and lower(fx_t.from_currency) = 'usd'
),

commission as ( -- CTE to extract out just Commissions from variable compensation base and apply transformations
    select
        vcb.variable_compensation_id,
        vcb.hris_profile_id,
        vcb.contract_oid,
        vcb.work_statement_id,
        vcb.frequency,
        vcb.status,
        vcb.type,
        vcb.compensation_amount as target_commission_amount,
        vcb.currency,
        round(target_commission_amount / fx_t.fx_rate, 2) as target_commission_amount_estimated_usd,
        vcb.effective_date,
        vcb.updated_at
    from last_variable_compensation as vcb
        left join last_currency_exchange_rates as fx_t
            on vcb.currency = fx_t.to_currency
    where lower(vcb.title) = 'commission' and lower(fx_t.from_currency) = 'usd'
),

final as (
    select
        coalesce(b.variable_compensation_id, c.variable_compensation_id) as variable_compensation_id,
        hp.worker_id,
        hp.preferred_name,
        coalesce(b.hris_profile_id, c.hris_profile_id) as hris_profile_id,
        coalesce(b.contract_oid, c.contract_oid) as contract_oid,
        b.frequency as bonus_frequency,
        b.currency as bonus_currency,
        b.target_bonus_amount,
        b.type as bonus_type,
        b.target_bonus_annual_amount as target_annual_bonus,
        b.target_bonus_annual_amount_estimated_usd,
        b.effective_date::date as bonus_effective_date,
        c.frequency as commission_frequency,
        c.type as commission_type,
        c.target_commission_amount as on_target_commission,
        c.currency as commission_currency,
        c.target_commission_amount_estimated_usd,
        c.effective_date::date as commission_effective_date
    from bonuses as b
        full outer join commission as c
            on b.contract_oid = c.contract_oid
        left join {{ ref('stg_deel_public__hris_profiles') }} as hp
            on coalesce(b.hris_profile_id, c.hris_profile_id) = hp.hris_profile_id

)

select * from final
