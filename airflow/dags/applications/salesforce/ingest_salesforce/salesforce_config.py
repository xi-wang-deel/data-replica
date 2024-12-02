MODELS_CONFIG = {
    "legal_entities": {
        "table_name": "OUTBOUND_INTEGRATIONS.DBT_OUTBOUND_SALESFORCE.OUTBOUND_SALESFORCE_LEGAL_ENTITY",
        "pk": "Legal_Entity_ID__c",
        "salesforce_object": "LegalEntity__c",
        "column_mappings": {
            "ORGANIZATION_ID": "ORGANIZATION_ID__c",
            "ACCOUNT_ID": "ACCOUNT_ID__c",
            "LEGAL_ENTITY_ID": "Legal_Entity_ID__c",
            "LEGAL_ENTITY_NAME": "Legal_Entity_Name__c",
            "LEGAL_TYPE": "Legal_Type__c",
            "ENTITY_TYPE": "Entity_Type__c",
            "COUNTRY_CODE": "Country_Code__c",
            "STREET": "Street__c",
            "ENTITY_CREATED_AT_STR": "Entity_Created_At__c",
        },
    },
    "accounts": {
        "table_name": "OUTBOUND_INTEGRATIONS.DBT_OUTBOUND_SALESFORCE.OUTBOUND_SALESFORCE_ACCOUNT",
        "pk": "ID",
        "salesforce_object": "Account",
        "column_mappings": {
            # "ORGANIZATION_ID": "Deel_Company_ID__c",
            "ACCOUNT_ID": "ID",
            "DEEL_SURVEY_ANSWER_ACCOUNTING": "Deel_Survey_Answer_Accounting__c",
            "DEEL_SURVEY_FREE_TEXT_ACCOUNTING": "Deel_Survey_Free_Text_Account__c",
            "DEEL_SURVEY_ANSWER_PAYROLL": "Deel_Survey_Answer_Payroll__c",
            "DEEL_SURVEY_FREE_TEXT_PAYROLL": "Deel_Survey_Free_Text_Payroll__c",
            "DEEL_SURVEY_ANSWER_APPLICANT_TRACKING": "Deel_Survey_Answer_Applicant_Tracking__c",
            "DEEL_SURVEY_FREE_TEXT_APPLICANT_TRACKING": "Deel_Survey_Free_Text_Applicant_Traking__c",
            "DEEL_SURVEY_ANSWER_HRIS": "Deel_Survey_Answer_HRIS__c",
            "DEEL_SURVEY_FREE_TEXT_HRIS": "Deel_Survey_Free_Text_HRIS__c",
            "DEEL_FIRST_PREPAID_INVOICE_PAYMENT_DATE": "Deel_First_Prepaid_Invoice_Payment_Date__c",
            "DEEL_LAST_PREPAID_INVOICE_PAYMENT_DATE": "Deel_Last_Prepaid_Invoice_Payment_Date__c",
        },
    },
    # "oppertunity": {
    #     "table_name": "OUTBOUND_INTEGRATIONS.DBT_OUTBOUND_SALESFORCE.OUTBOUND_SALESFORCE_OPPORTUNITY",
    #     "pk": "OpportunityId",
    #     "salesforce_object": "Opportunity",
    #     "column_mappings": {
    #         "OPPORTUNITY_ID": "OpportunityId",
    #         "DEEL_OPPORTUNITY_TYPE": "DeelOpportunityTypePick__c",
    #     },
    # },
    # "oppertunity_line_item": {
    #     "table_name": "OUTBOUND_INTEGRATIONS.DBT_OUTBOUND_SALESFORCE.OUTBOUND_SALESFORCE_OPPORTUNITY_LINE_ITEM",
    #     "pk": "Legal_Entity_ID__c",
    #     "salesforce_object": "OpportunityLineItem",
    #     "column_mappings": {
    #         "TBD": "TBD",
    #     },
    # }
}
