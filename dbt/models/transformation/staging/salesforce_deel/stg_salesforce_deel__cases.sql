-- stg_salesforce_deel__cases

{{ config(
    materialized = 'view',
    schema = 'salesforce_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select
        -- IDs
        id as case_id,
        case_number,
        owner_id as case_owner_id,
        account_id,
        contact_id,
        opportunity_name_c as opportunity_id,
        created_by_id as case_creator_id,
        record_type_id as case_record_type_id,


        -- Strings
        lower(status) as case_status,
        lower(subject) as case_subject,
        lower(priority) as case_priority,

        -- Booleans
        is_escalated,
        is_closed,
        evidence_approved_c as is_evidence_approved,
        manual_adjustment_c as is_manually_adjustmented,
       
        -- Timestamps
        created_date as created_at,
        closed_date as closed_at

    from {{ source('salesforce', 'case') }}
    where
        not is_deleted
        and not _fivetran_deleted
)

select * from final
