connection: "snowflake_analytics"

# Source schema includes

include: "/looker/views/core/*/*.view.lkml"
include: "/looker/views/core/*/*/*.view.lkml"

# Specific other schemas includes, order alphabetically

include: "/looker/views/deel_growth/salesforce/*/*salesforce_users.view.lkml"
include: "/looker/views/deel_growth/sales/*/*.view.lkml"



################
#---EXPLORES---#
################

access_grant: can_view_region_model {
  user_attribute: team
  allowed_values: [ "Data" ]
}

## DO NOT ADD ADDITIONAL EXPLORES W/O APPROVAL

## CODEOWNERS = Trevor Pahigian, Petter Premberg, Elijah Evans

explore: fact_organization_product_monthly {
  label: "Product Core KPIs (Monthly KPIs by Org)"
  view_label: ">> Core Monthly KPIs - by Org / BU / Product"
  description: "
  We have prepared a model at the granularity of month, organization, business unit, and primary product code. This modeling will aggregate many different data objects onto a single granularity for end-user consumption via our Looker Platform.

  This model contains information pertaining to various domains, Contracts, CSAT, Invoices, HR, Revenue, etc. in the goal to define a SSOT to be used across the Data Platform.

  Additionally, we join to views like salesforce user and organization for additional metadata.
  "
  join: fact_organization_monthly {
    relationship: many_to_one
    sql_on: ${fact_organization_product_monthly.reporting_month} = ${fact_organization_monthly.reporting_month}
    and ${fact_organization_product_monthly.organization_id} = ${fact_organization_monthly.organization_id};;
  }
  join: dim_organization {
    view_label: ">>> Organization Dimensions"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_organization_product_monthly.organization_id} = to_char(${dim_organization.organization_id}) ;;
  }
  join: salesforce_users {
    view_label: ">>> Account Owner Dimensions"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_organization_product_monthly.account_owner_id} = ${salesforce_users.user_id} ;;
  }
  join: dim_salesforce_user_csm {
    from: salesforce_users
    view_label: ">>> CSM Dimensions"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_organization.csm_id} = ${dim_salesforce_user_csm.user_id} ;;
  }
  join: dim_account_enriched {
    view_label: ">>> Organization Enrichment"
    relationship: many_to_one
    sql_on: ${dim_organization.account_id} = ${dim_account_enriched.account_id} ;;
  }

}


explore: fact_region_segment_product_monthly {
  label: "Commercial Core KPIs (Monthly KPIs by Region + Segment + Product)"
  view_label: ">> Core Deel KPIs - by Region / Sub-Region / Segment / BU / Product"
  description: "This is an experimental explore on Month / Region / SubRegion / Segment / BU / Product. The metrics are GTM and Revenue focused."
  join: fact_region_segment_monthly {
    relationship: many_to_one
    sql_on: ${fact_region_segment_product_monthly.reporting_month} = ${fact_region_segment_monthly.reporting_month}
      and ${fact_region_segment_product_monthly.region} = ${fact_region_segment_monthly.region}
      and ${fact_region_segment_product_monthly.sub_region} = ${fact_region_segment_monthly.sub_region}
      and ${fact_region_segment_product_monthly.segment} = ${fact_region_segment_monthly.segment};;
  }
}

explore: fact_organization_product_features_usage_monthly {
  label: "Product Data Hub: Core Deel Product KPIs (Monthly KPIs by Org)"
  view_label: "» Product Data Hub: Core Deel Product KPIs (Monthly KPIs by Org)"
  description: "This explore contains organization level product metrics at the granularity of organization / month. We join to Organization metadata."
  join: dim_organization {
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_organization_product_features_usage_monthly.organization_id} = to_char(${dim_organization.organization_id}) ;;
  }

  join: salesforce_users {
    from: salesforce_users
    view_label: "Customer Success Manager"
    type: left_outer
    relationship: many_to_one
    fields: [salesforce_users.manager_name]
    sql_on: ${dim_organization.csm_id} = ${salesforce_users.user_id} ;;
  }
}

explore: fact_product_recommendations_adoption {
  view_label: "» Product Recomendations Adoption - Evaluation model"
  description: "This model shows the product recommendation cycles and adoption status to track the success of recommendations made through various channels"
  join: dim_product_features {
    view_label: "Product / Feature details"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_product_recommendations_adoption.product} = ${dim_product_features.feature_name} ;;
  }

  join: dim_organization {
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_product_recommendations_adoption.organization_id} = to_char(${dim_organization.organization_id}) ;;
  }
}

explore: jobs_to_be_done {
  label: "Jobs To Be Done"
  view_label: "» Jobs To Be Done"
  description: "Jobs To Be Done"

  join: dim_user {
    view_label: "User Details"
    type: left_outer
    relationship: many_to_one
    sql_on: ${jobs_to_be_done.user_uuid} = ${dim_user.user_id} ;;
  }

  join: dim_jobs_to_be_done_attributes {
    view_label: "Jobs Details"
    type: left_outer
    relationship: many_to_one
    sql_on: ${jobs_to_be_done.job_name} = ${dim_jobs_to_be_done_attributes.job_name} ;;
  }
}


named_value_format: currency_value_format {
  value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
}
named_value_format: currency_value_format_2dec {
  value_format: "$0"
}
