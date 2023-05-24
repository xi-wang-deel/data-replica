-- int_shield_contracts.sql

{{
  config(
    materialized = 'table',
    unique_key = 'contract_id',
    schema = 'deel_shield',
    tags = ['hourly']
  )
}}

with sheild_contracts as (
    select *
    from {{ ref('stg_deel_public__shield_contracts') }}
),


latest_amendment as (
    select
        ws.contract_id,
        ws.contractor_signature as latest_contractor_signature,
        ws.contractor_signed_at as latest_contractor_signed_at,
        ws.client_signature as latest_deel_signature,
        ws.client_signed_at as latest_deel_signed_at
    from {{ ref('fact_work_statements') }} as ws
    qualify row_number() over(partition by contract_id order by created_at desc) = 1
),

work_statement_ct as (
    select
        ws.contract_id,
        count(*) as ct_ws
    from {{ ref('fact_work_statements') }} as ws
    group by 1
),

final as (
    select
        s.contract_id,
        s.shield_agreement_datum_id,
        s.is_shield_deposit_required_before_sign,
        s.is_deposit_required,
        la.latest_contractor_signature,
        la.latest_contractor_signed_at,
        la.latest_deel_signature,
        la.latest_deel_signed_at,
        s.client_signature as latest_client_signature,
        s.client_signed_at as latest_client_signed_at,
        iff(la.latest_contractor_signed_at is not null and latest_client_signed_at is not null, datediff('hour', greatest(la.latest_contractor_signed_at, latest_client_signed_at), la.latest_deel_signed_at), null) as hours_deel_signs_after_last_party,
        wsc.ct_ws as ct_work_statements,
        s.updated_at,
        s.created_at,
        s.deleted_at
    from sheild_contracts as s
        left join latest_amendment as la
            on s.contract_id = la.contract_id
        left join work_statement_ct as wsc
            on s.contract_id = wsc.contract_id
)

select *
from final

