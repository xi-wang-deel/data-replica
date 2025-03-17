import os


RAW_DB = os.getenv("SNOWFLAKE_RAW_DB", "DEV_RAW")
CONFIG = [
    {
        "table_name": f"{RAW_DB}.hofy_s3.rpt_revenues",
        "s3_key": "rpt_revenue_export/rpt_revenue_export.json.gz",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.dim_organizations",
        "s3_key": "dim_organizations/dim_organizations.json.gz",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.fct_bookings",
        "s3_key": "fct_bookings/fct_bookings.json.gz",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.fct_contributions_from_equipment",
        "s3_key": "fct_contributions_from_equipment/fct_contributions_from_equipment.json.gz",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.fct_leads",
        "s3_key": "fct_leads/fct_leads.json.gz",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.fct_opportunities",
        "s3_key": "fct_opportunities/fct_opportunities.json.gz",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.rpt_acquisition_performance_by_month",
        "s3_key": "rpt_acquisition_performance_by_month/rpt_acquisition_performance_by_month.json.gz",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.dim_items",
        "s3_key": "dim_items/dim_items.json.gz",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.dim_suppliers",
        "s3_key": "dim_suppliers/dim_suppliers.json.gz",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.dim_variants",
        "s3_key": "dim_variants/dim_variants.json.gz",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.fct_active_catalogue_by_country_by_day",
        "s3_key": "fct_active_catalogue_by_country_by_day/fct_active_catalogue_by_country_by_day.json.gz",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.fct_arr_contributions",
        "s3_key": "fct_arr_contributions/fct_arr_contributions.json.gz",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.fct_assignments",
        "s3_key": "fct_assignments/fct_assignments.json.gz",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.fct_collection_request_items",
        "s3_key": "fct_collection_request_items/fct_collection_request_items.json.gz",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.fct_collection_requests",
        "s3_key": "fct_collection_requests/fct_collection_requests.json.gz",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.fct_collections",
        "s3_key": "fct_collections/fct_collections.json.gz",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.fct_contract_addons",
        "s3_key": "fct_contract_addons/fct_contract_addons.json.gz",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.fct_contracts",
        "s3_key": "fct_contracts/fct_contracts.json.gz",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.fct_contributions_from_services",
        "s3_key": "fct_contributions_from_services/fct_contributions_from_services.json.gz",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.fct_daily_fixed_assets",
        "s3_key": "fct_daily_fixed_assets/fct_daily_fixed_assets.json.gz",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.fct_daily_inventory",
        "s3_key": "fct_daily_inventory/fct_daily_inventory.json.gz",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.fct_deliveries",
        "s3_key": "fct_deliveries/fct_deliveries.json.gz",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.fct_inspections",
        "s3_key": "fct_inspections/fct_inspections.json.gz",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.fct_invoice_entries",
        "s3_key": "fct_invoice_entries/fct_invoice_entries.json.gz",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.fct_invoices",
        "s3_key": "fct_invoices/fct_invoices.json.gz",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.fct_order_items",
        "s3_key": "fct_order_items/fct_order_items.json.gz",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.fct_orders",
        "s3_key": "fct_orders/fct_orders.json.gz",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.fct_product_hardware_policies",
        "s3_key": "fct_product_hardware_policies/fct_product_hardware_policies.json.gz",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.fct_purchase_contracts",
        "s3_key": "fct_purchase_contracts/fct_purchase_contracts.json.gz",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.fct_purchase_order_items",
        "s3_key": "fct_purchase_order_items/fct_purchase_order_items.json.gz",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.fct_purchase_orders",
        "s3_key": "fct_purchase_orders/fct_purchase_orders.json.gz",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.fct_rental_contracts",
        "s3_key": "fct_rental_contracts/fct_rental_contracts.json.gz",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.fct_request_items",
        "s3_key": "fct_request_items/fct_request_items.json.gz",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.fct_requests",
        "s3_key": "fct_requests/fct_requests.json.gz",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.fct_revenue_records",
        "s3_key": "fct_revenue_records/fct_revenue_records.json.gz",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.fct_saas_subscriptions",
        "s3_key": "fct_saas_subscriptions/fct_saas_subscriptions.json.gz",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.fct_shipments",
        "s3_key": "fct_shipments/fct_shipments.json.gz",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.fct_storage_assignments",
        "s3_key": "fct_storage_assignments/fct_storage_assignments.json.gz",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.mtr_organization_new_user_equip_rate_per_month",
        "s3_key": (
            "mtr_organization_new_user_equip_rate_per_month/"
            + "mtr_organization_new_user_equip_rate_per_month.json.gz"
        ),
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.mtr_organization_new_users_equipped_per_day",
        "s3_key": "mtr_organization_new_users_equipped_per_day/mtr_organization_new_users_equipped_per_day.json.gz",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.mtr_organization_service_uptake_by_month",
        "s3_key": "mtr_organization_service_uptake_by_month/mtr_organization_service_uptake_by_month.json.gz",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.mtr_organization_service_uptake_by_day",
        "s3_key": "mtr_organization_service_uptake_by_day/mtr_organization_service_uptake_by_day.json.gz",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.int_users",
        "s3_key": "int_users/int_users.json.gz",
    },
]

# this set of tables are only loaded when the DAG is triggered manually.
# They are a snapshot of the salesforce data and linkedin data. This data will not be updated.
HISTORICAL_CONFIG = [
    {
        "table_name": f"{RAW_DB}.hofy_s3.salesforce_Account",
        "s3_key": "Account/Account.csv",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.salesforce_AccountPartner",
        "s3_key": "AccountPartner/AccountPartner.csv",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.salesforce_Churn__c",
        "s3_key": "Churn__c/Churn__c.csv",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.salesforce_Contact",
        "s3_key": "Contact/Contact.csv",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.salesforce_Event",
        "s3_key": "Event/Event.json",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.salesforce_Lead",
        "s3_key": "Lead/Lead.json",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.salesforce_LeadHistory",
        "s3_key": "LeadHistory/LeadHistory.json",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.linkedin_si__Company_Profile__c",
        "s3_key": "linkedin_si__Company_Profile__c/linkedin_si__Company_Profile__c.csv",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.linkedin_si__Company_Profile__Share",
        "s3_key": "linkedin_si__Company_Profile__Share/linkedin_si__Company_Profile__Share.csv",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.salesforce_Offboarding__c",
        "s3_key": "Offboarding__c/Offboarding__c.csv",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.salesforce_Onboarding__c",
        "s3_key": "Onboarding__c/Onboarding__c.csv",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.salesforce_Opportunity",
        "s3_key": "Opportunity/Opportunity.csv",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.salesforce_OpportunityHistory",
        "s3_key": "OpportunityHistory/OpportunityHistory.csv",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.salesforce_Task",
        "s3_key": "Task/Task.csv",
    },
    {
        "table_name": f"{RAW_DB}.hofy_s3.salesforce_User",
        "s3_key": "User/User.csv",
    },
]
