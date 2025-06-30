-- base_salesforce_deel__cases

{{ config(
    materialized = 'table',
    schema = 'salesforce_deel',
    tags = ['bi_daily']
  )
}}

with cases as (
    select * from {{ ref('stg_salesforce_deel__cases') }}
),

record_types as (
    select * from {{ ref('stg_salesforce_deel__record_types') }}
    where record_type_sobject_type = 'case'
),

final as (
    select
        c.*,
        rt.record_type as case_record_type,
        case
            when rt.record_type = 'prospect opportunity evidence' and is_evidence_approved = true then 'SDR'
            when rt.record_type = 'partner re-attribution' and case_status = 'approved' then 'Partner'
        end qsc_reattribution_case
    from
        cases as c
        left join record_types as rt
            on c.case_record_type_id = rt.record_type_id
)

select * from final
