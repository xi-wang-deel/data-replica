alter table TRANSFORMATION.dbt_marketing.INT_SALESFORCE_OPPORTUNITY_OWNERS
    add opportunity_owner_role varchar(765);

alter table TRANSFORMATION.dbt_marketing.INT_SALESFORCE_OPPORTUNITY_OWNERS
    add opportunity_owner_seniority_level varchar(765);

alter table TRANSFORMATION.dbt_marketing.INT_SALESFORCE_OPPORTUNITY_OWNERS
    add opportunity_owner_is_manager varchar(765);

alter table TRANSFORMATION.dbt_marketing.INT_SALESFORCE_OPPORTUNITY_OWNERS
    add opportunity_owner_products varchar(765);

alter table TRANSFORMATION.dbt_marketing.INT_SALESFORCE_OPPORTUNITY_OWNERS
    add opportunity_owner_region_tier varchar(765);

alter table TRANSFORMATION.dbt_marketing.INT_SALESFORCE_OPPORTUNITY_OWNERS
    add opportunity_owner_deel_department varchar(765);

alter table TRANSFORMATION.dbt_marketing.INT_SALESFORCE_OPPORTUNITY_OWNERS
    add opportunity_sdr_owner_role varchar(765);

alter table TRANSFORMATION.dbt_marketing.INT_SALESFORCE_OPPORTUNITY_OWNERS
    add opportunity_sdr_owner_seniority_level varchar(765);

alter table TRANSFORMATION.dbt_marketing.INT_SALESFORCE_OPPORTUNITY_OWNERS
    add opportunity_sdr_owner_is_manager varchar(765);

alter table TRANSFORMATION.dbt_marketing.INT_SALESFORCE_OPPORTUNITY_OWNERS
    add opportunity_sdr_owner_products varchar(765);

alter table TRANSFORMATION.dbt_marketing.INT_SALESFORCE_OPPORTUNITY_OWNERS
    add opportunity_sdr_owner_region_tier varchar(765);

alter table TRANSFORMATION.dbt_marketing.INT_SALESFORCE_OPPORTUNITY_OWNERS
    add opportunity_sdr_owner_deel_department varchar(765);


update TRANSFORMATION.DBT_MARKETING.INT_SALESFORCE_OPPORTUNITY_OWNERS
set opportunity_owner_role = ss.ROLE_C,
    opportunity_owner_seniority_level = ss.SENIORITY_LEVEL_C,
    opportunity_owner_is_manager = ss.IS_MANAGER_C,
    opportunity_owner_products = ss.PRODUCTS_C,
    opportunity_owner_region_tier = ss.REGION_TIER_C,
    opportunity_owner_deel_department = ss.DEEL_DEPARTMENT_C
from transformation.dbt_salesforce.sf_users_snapshot ss
where ss.user_id = INT_SALESFORCE_OPPORTUNITY_OWNERS.opportunity_owner_id
  and INT_SALESFORCE_OPPORTUNITY_OWNERS.opportunity_created_at between ss.dbt_valid_from and coalesce(dbt_valid_to, current_timestamp)
  and INT_SALESFORCE_OPPORTUNITY_OWNERS.OPPORTUNITY_CREATED_AT>current_date-10;

update TRANSFORMATION.DBT_MARKETING.INT_SALESFORCE_OPPORTUNITY_OWNERS
set opportunity_sdr_owner_role = ss.ROLE_C,
    opportunity_sdr_owner_seniority_level = ss.SENIORITY_LEVEL_C,
    opportunity_sdr_owner_is_manager = ss.IS_MANAGER_C,
    opportunity_sdr_owner_products = ss.PRODUCTS_C,
    opportunity_sdr_owner_region_tier = ss.REGION_TIER_C,
    opportunity_sdr_owner_deel_department = ss.DEEL_DEPARTMENT_C
from transformation.dbt_salesforce.sf_users_snapshot ss
where ss.user_id = INT_SALESFORCE_OPPORTUNITY_OWNERS.opportunity_sdr_owner_id
  and INT_SALESFORCE_OPPORTUNITY_OWNERS.opportunity_created_at
      between ss.dbt_valid_from and coalesce(dbt_valid_to, current_timestamp);
