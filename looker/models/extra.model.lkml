connection: "snowflake_analytics"

# Source schema includes

include: "/looker/views/contracts/extra/base/dim_anon_report_organizations.view.lkml"
include: "/looker/views/contracts/extra/base/dim_candidates.view.lkml"
include: "/looker/views/contracts/extra/base/dim_partner_settings.view.lkml"
include: "/looker/views/contracts/extra/base/dim_requisitions.view.lkml"
include: "/looker/views/contracts/extra/base/dim_vendor_requisitions.view.lkml"
include: "/looker/views/contracts/extra/base/fact_anon_reports.view.lkml"
include: "/looker/views/contracts/extra/base/fact_anon_report_replies.view.lkml"
include: "/looker/views/contracts/extra/*/*fact_requisition_activity.view.lkml"
include: "/looker/views/contracts/extra/base/fact_talent_partners.view.lkml"
include: "/looker/views/contracts/extra/base/ic_health_insurance.view.lkml"
include: "/looker/views/contracts/extra/base/dim_equity_onboarding_tracker.view.lkml"
include: "/looker/views/contracts/extra/base/fact_equity_daily_mrr_metrics.view.lkml"

# Specific other schemas includes, order alphabetically
include: "/looker/views/core/base/dim_contracts.view.lkml"
include: "/looker/views/core/base/dim_organization.view.lkml"
include: "/looker/views/core/refined/+dim_contracts.view.lkml"
include: "/looker/views/core/utilities/base/dim_country.view.lkml"


#####################
#---ACCESS GRANTS---#
#####################

access_grant: can_access_pii_data {
  user_attribute: can_access_pii_data
  allowed_values: [ "yes" ]
}

################
#---EXPLORES---#
################

explore: dim_requisitions {
  label: "Deel Talent"
  from: dim_requisitions
  view_label: "Requisitions"

  join: dim_vendor_requisitions {
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_requisitions.requisition_id} = ${dim_vendor_requisitions.requisition_id} ;;
    view_label: "Vendor Requisitions"
  }

  join: fact_talent_partners {
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_vendor_requisitions.vendor_id} = ${fact_talent_partners.vendor_id} ;;
    view_label: "Talent Partners"
  }

  join: dim_candidates {
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_vendor_requisitions.vendor_requisition_id} = ${dim_candidates.vendor_requisition_id} ;;
    view_label: "Candidates"
  }

  join: dim_partner_settings {
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_requisitions.organization_id} = ${dim_partner_settings.organization_id} ;;
    view_label: "Candidates"
  }

  join: organization {
    view_label: "Organizations"
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_requisitions.organization_id} = ${organization.id} ;;
    fields: [organization.company_name]
  }

  join: contracts {
    view_label: "Contracts"
    from: dim_contracts
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_candidates.contract_id} = ${contracts.contract_id} ;;
    fields: [
        contracts.activated_at_date,
        contracts.activated_at_month,
        contracts.contract_oid,
        contracts.contract_type_group,
        contracts.contract_type_main,
        contracts.contract_type,
        contracts.created_at_date,
        contracts.created_at_month,
        contracts.is_shielded,
        contracts.start_date,
        contracts.status
      ]
  }
}

explore: fact_talent_partners {
  label: "Deel Talent Partners"
  from: fact_talent_partners
  view_label: "» Talent Partners"

   join: dim_vendor_requisitions {
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_talent_partners.vendor_id} = ${dim_vendor_requisitions.vendor_id} ;;
    view_label: "Vendor Requisitions"
  }

  join: dim_requisitions {
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_vendor_requisitions.requisition_id} = ${dim_requisitions.requisition_id} ;;
    view_label: "Requisitions"
  }

  join: dim_candidates {
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_vendor_requisitions.vendor_requisition_id} = ${dim_candidates.vendor_requisition_id} ;;
    view_label: "Candidates"
  }
}

explore: fact_requisition_activity {
  label: "Deel Talent - Activity"
  from: fact_requisition_activity
  view_label: "» Requisitions activity"
}

explore: ic_health_insurance {
  label: "IC Health Insurance"
  view_label: "» IC Health Insurance"
  join: dim_contracts {
    view_label: "Contracts"
    type: left_outer
    relationship: many_to_one
    fields: [
      dim_contracts.contract_type_group,
      dim_contracts.is_shielded,
      dim_contracts.company_name,
      dim_contracts.status
      ]
    sql_on: ${ic_health_insurance.contract_id} = ${dim_contracts.contract_id} ;;
  }
  join: dim_country {
    view_label: "Country"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_contracts.worker_residential_country} = ${dim_country.alpha_2} ;;
  }
}


explore: dim_equity_onboarding_tracker {
  view_label: "» Equity Onboarding Tracker"
}

explore:fact_equity_daily_mrr_metrics {
  view_label: "» Equity Daily MRR Metrics"
}


explore: dim_anon_report_organizations {
  label: "Anonymous Reporting"
  from: dim_anon_report_organizations
  view_label: "» Organizations with AR"

  join: fact_anon_reports {
    view_label: "Reports"
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_anon_reports.organization_id} = ${dim_anon_report_organizations.organization_id} ;;
  }

  join: fact_anon_report_replies {
    view_label: "Replies"
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_anon_report_replies.anon_report_id} = ${fact_anon_reports.anon_report_id} ;;
  }

  join: organization {
    view_label: "Organization details"
    from: dim_organization
    type: left_outer
    relationship: one_to_one
    sql_on: ${dim_anon_report_organizations.organization_id} = ${organization.id} ;;
  }


}
