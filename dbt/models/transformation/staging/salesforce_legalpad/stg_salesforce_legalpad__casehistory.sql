--stg_salesforce_legalpad__casehistory.sql

{{
  config(
    materialized = 'view',
    schema = 'salesforce_legalpad',
    tags = ['legalpad']
  )
}}

with source as (
    select
        id as case_history_record_id,
        case_id as sf_case_id,
        created_by_id,

        -- strings
        case field
            when 'Stage__c' then 'stage'
            when 'Substage_Onboarding__c' then 'substage_onboarding'
            when 'Projected_Ship_Date__c' then 'projected_ship_date'
            when 'AN_Shipping_Tracking_Number__c' then 'an_shipping_tracking_number'
            when 'Priority' then 'priority'
            when 'Contact' then 'contact'
            when 'Last_Action_Date__c' then 'last_action_date'
            when 'Engaged_Attorney__c' then 'engaged_attorney'
            when 'Description' then 'description'
            when 'Owner' then 'owner'
            when 'created' then 'created'
            when 'Last_Action__c' then 'last_action'
            when 'Engagement_Letter_Signatory_Case__c' then 'engagement_letter_signatory_case'
            when 'Status' then 'status'
            when 'Outgoing_USCIS_Receipt_Number__c' then 'outgoing_uscis_receipt_number'
            when 'Subject' then 'subject'
            when 'Case_Record_Subtype__c' then 'case_record_subtype'
            when 'RecordType' then 'record_type'
            when 'Stalled__c' then 'stalled'
            when 'Stall_Reason__c' then 'stall_reason'
            when 'ownerAssignment' then 'owner_assignment'
            else field
        end as field,
        data_type,
        old_value,
        new_value,

        -- dates
        created_date,
        _fivetran_synced
    from {{ source('salesforce_legalpad', 'case_history') }}
    where
        is_deleted = false
    )

select *
from source
