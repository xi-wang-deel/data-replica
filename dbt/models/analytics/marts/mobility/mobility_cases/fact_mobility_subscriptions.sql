-- fact_mobility_subscriptions

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'subscription_id',
    tags = ['hourly', 'mobility']
  )
}}

with fee_discount as (
    select entity_tags.organization_id
    from {{ ref('stg_deel_public__entity_tags') }} as entity_tags
        inner join {{ ref('stg_deel_public__tags') }} as tags
            on entity_tags.tag_id = tags.id
    where tags.name = 'visa management fee discount'
    group by entity_tags.organization_id
),

first_vmf_revenue as (
    select
        contract_id,
        min(revenue_date) as first_vmf_date
    from {{ ref('rev_mobility') }}
    where report_type in ('eor_visa_management_fee')
    group by 1
),

quote_creation_agent as (
-- we need to get the last agent that created a quote for the contract, as this is the most likely to have created the VMF quote
    select
        c.contract_id,
        pq.quote_creation_agent
    from
        {{ ref('int_mobility_cases') }} as c
        join {{ ref('int_mobility_processes') }} as p
            on c.case_id = p.case_id
        join {{ ref('int_mobility_process_quotes') }} as pq
            on p.process_id = pq.process_id
    where pq.quote_creation_agent is not null
    qualify row_number() over (partition by c.contract_id order by pq.created_at desc) = 1
),

final as (
    select
        sub.subscription_id,
        sub.profile_id,
        sub.contract_oid,
        con.contract_id,
        fd.organization_id is null as has_visa_management_fee_discount,
        sub.management_fee_amount,
        sub.management_fee_amount_usd,
        sub.management_fee_local_currency,
        vmf.first_vmf_date,
        qca.quote_creation_agent,
        sub.created_at,
        sub.updated_at
    from {{ ref('stg_deel_mobility__subscriptions') }} as sub
        left join {{ ref('int_contracts') }} as con
            on sub.contract_oid = con.contract_oid
        left join fee_discount as fd
            on con.organization_id = fd.organization_id
        left join first_vmf_revenue as vmf
            on con.contract_id = vmf.contract_id
        left join quote_creation_agent as qca
            on con.contract_id = qca.contract_id
)

select * from final
