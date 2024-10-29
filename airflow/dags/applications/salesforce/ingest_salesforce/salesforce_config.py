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
    }
}
