--stg_salesforce_legalpad__case_snapshot.sql

{{
  config(
    materialized = 'view',
    schema = 'salesforce_legalpad',
    tags = ['legalpad']
  )
}}

with source as (
    select
        --ids
        id as case_snapshot_record_id,
        case_id_c as sf_case_id,
        created_by_id,
        last_modified_by_id,
        account_id_c as account_id,
        beneficiary_applicant_id_c as beneficiary_applicant_id,
        contact_id_c as contact_id,

        --strings
        account_executive_c as account_executive,
        account_name_c as account_name,
        beneficiary_applicant_c as beneficiary_applicant,
        name as snapshot_name,
        case_owner_c as case_owner,
        collaborating_is_c as collaborating_is,
        contact_name_c as contact_name,
        engaged_attorney_c as engaged_attorney,
        priority_c as priority,
        stage_c as case_stage,
        status_c as case_status,
        subject_c as case_subject,
        substage_c as case_substage,
        opportunity_name_c as opportunity_name,

        --numerics
        case_number_c as case_number,

        --booleans
        is_deleted,
        --coalesce(date_part(day, created_date) = 1, false) as is_first_day_of_month,
        coalesce(stage_c in (
            'Intakes',
            'Intakes Sent',
            'Intakes Received',
            'Intakes Review',
            'Case Strategy',
            'Drafting + Client Review',
            'LCA',
            'RFE Received + Scheduling Call',
            'RFE Strategy',
            'Awaiting RFE Docs/Info',
            'RFE Response Prep'
        )
        and status_c in ('Open', 'Pending Assignment'),
        false) as is_active_case,

        --timestamps
        date_time_case_closed_c as case_closed_timestamp,
        date_time_case_opened_c as case_opened_timestamp,

        --dates
        date_trunc(month, created_date) as snapshot_month,
        created_date::date as snapshot_created_date,
        last_modified_date,
        last_action_date_c as last_action_date,
        projected_ship_date_c as projected_ship_date,
        _fivetran_synced,
        _fivetran_deleted
    from {{ source('salesforce_legalpad', 'case_snapshot') }}
)

select *
from source
