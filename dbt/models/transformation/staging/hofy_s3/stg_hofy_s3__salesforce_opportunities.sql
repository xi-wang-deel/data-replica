-- stg_hofy_s3__salesforce_opportunities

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
        "OwnerId" as owner_id,
        "AccountId" as account_id,
        "CreatedById" as created_by_id,
        "LastModifiedById" as last_modified_by_id,
        "CreatedDate" as created_at,
        try_to_timestamp_ntz("CreatedDate", 'YYYY-MM-DD HH24:MI:SS UTC')::date as created_date,
        "LastModifiedDate" as last_modified_at,
        "CloseDate"::date as close_date,
        "Name" as opportunity_name,
        case
            when "RecordTypeId" = '0128d000000xkBVAAY' then 'Existing Customer'
            when "RecordTypeId" = '0128d000000xkBQAAY' then 'New Customer'
            when "RecordTypeId" = '0128d000000xkBaAAI' then 'Potential Partnership'
            when "RecordTypeId" = '012Pz000000ufmrIAA' then 'Renewal'
            else 'Unknown'
        end as opportunity_type,
        "LeadSource" as lead_source_category,
        "Lead_Source__c" as lead_source,
        "Partner__c" as partner_id,
        "Partner_name__c" as partner_name,
        "Fiscal" as fiscal_period,
        "FiscalQuarter" as fiscal_quarter,
        "FiscalYear" as fiscal_year,
        "StageName" as stage,
        "ForecastCategory" as forecast_category,
        "Gong__Gong_Count__c" as gong_count,
        "PushCount" as push_count,
        "Probability" as probability,
        "CurrencyIsoCode" as currency,
        "Amount" as amount,
        "ExpectedRevenue" as expected_amount,
        "Post_Win_Deal_Target__c" as revised_amount,
        "Revised_Expected_Amount__c" as revised_expected_amount,
        "Final_Deal_Target__c" as final_deal_target_amount,
        "Volume_Discount__c" as volume_discount,
        "Discounting_language__c" as discounting_description,
        "IsWon" as is_won,
        "Won_at__c" as won_at,
        "IsClosed" as is_closed,
        "IsDeleted" as is_deleted,
        "HasOpenActivity" as is_activity_open,
        "Discovery_Completed__c" as is_discovery_completed,
        "Business_stakeholder_requested__c" as is_business_stakeholder_requested,
        "Budget_Confirmed__c" as is_budget_confirmed,
        "ROI_Analysis_Completed__c" as is_roi_analysis_completed,
        "Deal_Specs_Confirmed__c" as is_deal_spec_confirmed,
        "Custom_Discount_Approved__c" as is_custom_discount_approved,
        "Custom_Terms_of_Service_Approved__c" as is_custom_terms_of_service_approved,
        "Credit_request_form_completed__c" as is_credit_request_form_completed,
        "Requires_Approval__c" as is_requires_approval,
        "Pending_Approval__c" as is_pending_approval,
        "Deal_desk_approved__c" as is_deal_desk_approved,
        "Quote_Created_in_Deal_Hub__c" as is_quote_created,
        "Contract_Sent_by_DH__c" as is_contract_sent,
        "Signed_Contract_Uploaded__c" as is_signed_contract_uploaded,
        "Org_setup_requested__c" as is_org_setup_requested,
        "HasOpportunityLineItem" as has_opportunity_line_item,
        "HasOverdueTask" as has_overdue_task,
        "Is_First_Order_Date_Today__c" as is_first_order_date_today,
        "Identified_by_CS__c" as was_identified_by_cs,
        "Dont_send_instant_contract__c" as was_dont_send_instant_contract,
        "Project_Bitepoint__c" as was_project_bitepoint,
        "Unbundling_and_Purchasing_MVP__c" as was_unbundling_and_purchasing_mvp,
        "WIP_Credit_check_link__c" as credit_check_form_link,
        lower("Name") like '%unbundled terms%' as is_contract_terms_change,
        "Signed_At__c" as contract_signed_at,
        try_to_timestamp_ntz("Signed_At__c", 'YYYY-MM-DD HH24:MI:SS UTC')::date as contract_signed_date,
        "Loss_Category__c" as loss_category,
        "Loss_Category_Other__c" as loss_category_other,
        "Loss_Reason__c" as loss_reason,
        "Loss_Detail__c" as loss_detail

    from {{ source('hofy_s3', 'salesforce_opportunity') }}

)

select *
from final
