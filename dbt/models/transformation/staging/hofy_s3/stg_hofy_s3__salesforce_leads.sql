-- stg_hofy_s3__salesforce_leads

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
        "CreatedById" as created_by,
        "Has_Linked_Account__c" as has_linked_account,
        "ConvertedAccountId" as account_id,
        "Submitted_for_Approval__c" as is_submitted_for_approval,
        "IsConverted" as is_converted,
        "ConvertedOpportunityId" as opportunity_id,
        "OwnerId" as owner_id,
        "Sales_Territory__c" as sales_territory,
        "Company" as company_name,
        "Title" as contact_job_title,
        "Industry" as industry_l1,
        "Partner_Type__c" as partner_type,
        "Website" as website,
        "Status" as status,
        "Booking_Status_CP__c" as booking_status,
        "Disqualified_Reason__c" as disqualified_reason,
        "outreach_actively_in_sequence__c" as outreach_activity_in_sequence,
        "outreach_current_sequence_step__c" as outreach_current_sequence_step,
        "Country" as country,
        "Approved__c" as is_approved,
        "Meeting_Type_CP__c" as meeting_type,
        "Nurture_Reason__c" as nurture_reason,
        "CreatedDate" as created_at,
        "Create_Date_w_o_Time__c" as created_date,
        "LeadSource" as lead_source_category,
        "Lead_Source__c" as lead_source,
        "Lead_Source_Priority__c" as lead_source_priority,
        "First_Response_Time__c" as first_responded_at,
        "First_Response__c" as first_responded_date,
        "Indicated_Timeframe__c" as indicated_timeframe,
        "Referred_Date_Time__c" as referred_at,
        "ConvertedDate" as converted_date,
        "Last_Email_Sent_Date_Time__c" as last_email_sent_at,
        "Last_Email_Recieved_Date__c" as last_remail_received_date,
        "LastActivityDate" as last_activity_date,
        "Referral_Partner_CP__c" as referral_partner,
        "Referral_Partner__c" as referral_partner_account_id,
        "Hiring_strategy__c" as hiring_strategy,
        coalesce("Company_Size_Segment__c", "Total_number_of_employees__c") as company_size_segment,
        "NumberOfEmployees" as number_of_employees,
        "No_of_countries_staff_is_based_in__c" as number_of_countries_staff_is_based_in,
        --"LinkedIn_Company_Size__c" as number_of_employees_from_linkedin, missing from source
        "Number_of_remote_employees__c" as number_of_remote_employees,
        "Number_of_remote_workers_outside_home__c" as number_of_remote_employees_outside_home,
        "UTM_source__c" as utm_source,
        "UTM_medium__c" as utm_medium,
        "UTM_campaign__c" as utm_campaign,
        "UTM_content__c" as utm_content,
        "UTM_term__c" as utm_term,
        to_date("UTM_Data_DateTimestamp__c", 'YYYYMMDD') as utm_attribution_date,
        "GCLID__c" as gclid,
        "DoNotCall" as do_not_call,
        "IsDeleted" as is_deleted

    from {{ source('hofy_s3', 'salesforce_lead') }}

)

select *
from final
