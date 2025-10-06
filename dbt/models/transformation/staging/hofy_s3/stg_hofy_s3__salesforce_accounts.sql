-- stg_hofy_s3__salesforce_accounts

{{
  config(
    materialized = 'view',
    schema = 'hofy_s3',
    tags = ['hofy']
  )
}}

with final as (

    select
        "Id" as id,
        to_date(to_timestamp("CreatedDate", 'YYYY-MM-DD HH24:MI:SS UTC')) as created_date,
        case
            when
                try_cast("Hofy_Organization_ID__c" as int) is not null
                then cast("Hofy_Organization_ID__c" as int)
        end as organization_id_deprecated,
        case
            when
                try_cast("Hofy_Organization_ID__c" as int) is null
                and "Hofy_Organization_ID__c" is not null
                then cast("Hofy_Organization_ID__c" as string)
        end as organization_id_uuid,
        "Name" as organization_name,
        "Handover_Date__c" as handover_date,
        "Hofy_Admin_Panel_URL__c" as admin_panel_url,
        "OwnerId" as account_owner_id,
        "Sales_Territory__c" as territory,
        "Company_Size_Segment__c" as company_size_segment,
        "NumberOfEmployees" as company_headcount_salesforce,
        "Headcount_from_Linkedin__c" as company_headcount_linkedin,
        "Onboarding_Status__c" as onboarding_status,
        "Date_Onboarding_Call_Completed__c" as onboarding_call_completed_date,
        "Date_Onboarding_Administration_Completed__c" as onboarding_admin_completed_date,
        "Days_since_Onboarding__c" as days_since_onboarded,
        "Onboarding_Card_Link__c" as onboarding_notion_card_url,
        "RecordTypeId" as record_type_id,
        "IsDeleted" as is_deleted,
        "Classification__c" as classification,
        "Hubspot_Record_ID_Companies__c" is not null as is_hubspot_linked,
        "Stage__c" as pipeline_stage,
        "Locations__c" as locations,
        "Domain__c" as domain,
        "Industries__c" as industry_l1,
        "Onboarding_Specialist_Owner__c" as onboarding_specialist_owner_id,
        "Customer_Success_Manager_Owner__c" as customer_success_owner_id,
        "Account_Executive_Owner__c" as account_executive_owner_id,
        "Cognism_ID__c" as cognism_id

    from {{ source('hofy_s3', 'salesforce_account') }}

)

select *
from final
