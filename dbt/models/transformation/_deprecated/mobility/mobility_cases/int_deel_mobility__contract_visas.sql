-- int_deel_mobility__contract_visas

{{
  config(
    materialized = 'table',
    schema = 'mobility',
    enabled = false,
    tags = ['hourly']
  )
}}

with most_recent_visas as (
    select
        contract_id,
        is_sponsored_by_deel,
        document_type_id
    from
        {{ ref('stg_deel_mobility__immigration_wallets') }}
    qualify
        row_number() over (partition by contract_id order by created_at desc) = 1
),

final as (
-- this union includes both past data, which only covered EOR contracts, and new data that includes all mobility cases data and its the source of truth
    select
        stg_c.contract_id,
        true as has_work_visa,
        doc_types.document_type_name as visa_type,
        types.case_type_name in ('EOR_VISA_APPLICATION', 'PRE_HIRE_EOR_VISA_APPLICATION') as is_sponsored_by_deel
    from
        {{ ref('stg_deel_mobility__cases') }} as cases
        inner join {{ ref('stg_deel_public__contract') }} as stg_c
            on cases.contract_oid = stg_c.contract_oid
        left join {{ ref('stg_deel_mobility__document_types') }} as doc_types
            on cases.visa_type_id = doc_types.document_type_id
        left join {{ ref('stg_deel_mobility__case_types') }} as types
            on cases.case_type_id = types.case_type_id
    where
        cases.status = 'CLOSED'
        and cases.new_case_id is null
        and cases.closure_reason_type is null
    qualify
        row_number() over (partition by cases.contract_oid order by cases.created_at desc) = 1

    union all

    select
        eor.contract_id,
        eor.has_work_visa,
        vt.name as visa_type,
        vis.is_sponsored_by_deel
    from {{ ref('stg_deel_public__eor_contracts') }} as eor
        left join {{ ref('stg_deel_public__contract') }} as stg_c
            on eor.contract_id = stg_c.contract_id
        left join {{ ref('stg_deel_mobility__contracts') }} as cs
            on stg_c.contract_oid = cs.contract_oid
        left join most_recent_visas as vis
            on cs.id = vis.contract_id
        left join {{ ref('stg_deel_mobility__visa_types') }} as vt
            on vis.type_id = vt.id
        left join {{ ref('stg_deel_mobility__cases') }} as cases
            on stg_c.contract_oid = cases.contract_oid
    where
        cases.case_id is null
        and eor.has_work_visa
)

select *
from final
