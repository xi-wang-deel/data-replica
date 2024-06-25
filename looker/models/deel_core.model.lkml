connection: "snowflake_analytics"

include: "/looker/views/dbt_postgres_rds/*.view.lkml"
include: "../views/dbt_sales/*.view.lkml"
include: "../views/dbt_success/*.view.lkml"
include: "../views/dbt_success/*/*.view.lkml"
include: "../views/dbt_product/integrations/*/*.view.lkml"
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_core/base/*.view.lkml"
include: "../views/dbt_core/refined/*.view.lkml"
include: "../views/dbt_admin/*/*.view.lkml"

access_grant: can_view_region_model {
  user_attribute: team
  allowed_values: [ "Data" ]
}

## DO NOT ADD ADDITIONAL EXPLORES W/O APPROVAL

## CODEOWNERS = Trevor Pahigian, Petter Premberg, Elijah Evans

explore: fact_organization_daily {
  label: "Core Deel KPIs (Daily KPIs by Org)"
  description: "
  We have prepared a model at the granularity of day, organization, business unit, and primary product code. This modeling will aggregate many different data objects onto a single granularity for end-user consumption via our Looker Platform.

  This model contains information pertaining to various domains, Contracts, CSAT, Invoices, HR, Revenue, etc. in the goal to define a SSOT to be used across the Data Platform.

  Additionally, we join to views like salesforce user and organization for additional metadata.
  "
  join: dim_organization {
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_organization_daily.organization_id} = to_char(${dim_organization.organization_id}) ;;
  }
  join: dim_salesforce_user {
    view_label: "Account Owner"
    from: dim_salesforce_user
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_organization.owner_id} = ${dim_salesforce_user.user_id} ;;
  }
  join: dim_salesforce_user_csm {
    from: dim_salesforce_user
    view_label: "Customer Success Manager"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_organization.csm_id} = ${dim_salesforce_user_csm.user_id} ;;
  }
}

explore: fact_organization_monthly {
  label: "Core Deel KPIs (Monthly KPIs by Org)"
  description: "
  We have prepared a model at the granularity of month, organization, business unit, and primary product code. This modeling will aggregate many different data objects onto a single granularity for end-user consumption via our Looker Platform.

  This model contains information pertaining to various domains, Contracts, CSAT, Invoices, HR, Revenue, etc. in the goal to define a SSOT to be used across the Data Platform.

  Additionally, we join to views like salesforce user and organization for additional metadata.
  "
  join: dim_organization {
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_organization_monthly.organization_id} = to_char(${dim_organization.organization_id}) ;;
  }
  join: dim_salesforce_user {
    view_label: "Account Owner"
    from: dim_salesforce_user
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_organization.owner_id} = ${dim_salesforce_user.user_id} ;;
  }
  join: dim_salesforce_user_csm {
    from: dim_salesforce_user
    view_label: "Customer Success Manager"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_organization.csm_id} = ${dim_salesforce_user_csm.user_id} ;;
  }
}

explore: fact_region_monthly {
  label: "Metrics Cube - Dimensions -> Month / Region / SubRegion / Segment / BU / Product"
  description: "This is an experimental explore. It is a metrics cube with pre-calculated metrics at each different permutation of the five dimensions. The metrics are GTM and Revenue focused."
  required_access_grants: [can_view_region_model]
}

explore: fact_region_segment_product_monthly {
  description: "This is an experimental explore on Month / Region / SubRegion / Segment / BU / Product. The metrics are GTM and Revenue focused."
  required_access_grants: [can_view_region_model]
  join: fact_region_segment_monthly {
    relationship: many_to_one
    sql_on: ${fact_region_segment_product_monthly.reporting_month} = ${fact_region_segment_monthly.reporting_month}
      and ${fact_region_segment_product_monthly.region} = ${fact_region_segment_monthly.region}
      and ${fact_region_segment_product_monthly.sub_region} = ${fact_region_segment_monthly.sub_region}
      and ${fact_region_segment_product_monthly.segment} = ${fact_region_segment_monthly.segment};;
  }
}

explore: fact_organization_product_usage_daily {
  label: "Product Data Hub: Core Deel Product KPIs (Daily KPIs by Org)"
  view_label: "» Product Data Hub: Core Deel Product KPIs (Daily KPIs by Org)"
  description: "This explore contains organization level product metrics at the granularity of organization / date. We join to Organization metadata."
  join: dim_organization {
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_organization_product_usage_daily.organization_id} = to_char(${dim_organization.organization_id}) ;;
  }
}


named_value_format: currency_value_format {
  value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
}
named_value_format: currency_value_format_2dec {
  value_format: "$0"
}
