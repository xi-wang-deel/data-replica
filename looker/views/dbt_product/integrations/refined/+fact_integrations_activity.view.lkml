include: "/looker/views/dbt_product/integrations/base/fact_integrations_activity.view.lkml"
view: +fact_integrations_activity {

  dimension: primary_key {
    type: string
    sql: concat(${date_date},${integration_surrogate_key}) ;;
    primary_key: yes
    hidden: yes
  }

  measure: organization_count {
    label: "Count Unique Organization Id"
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [organization.account_name, organization.csm, organization.csm_tier, organization.organization_admin_emails, integration_id, type, status]
    link: {label: "Organizations by CSM" url: "{{ drill_organizations_by_csm._link }}&sorts=fact_integrations_activity.organization_count+desc"}
    }

  measure: count_unique_integration_id {
    type: count_distinct
    sql: ${integration_id} ;;
    link: {label: "Integrations by CSM" url: "{{ drill_integrations_by_csm._link }}&sorts=fact_integrations_activity.count_unique_integration_id+desc"}
    link: {label: "Integration Details"  url: "{{ drill_integrations._link }}&sorts=fact_integrations_activity.status+asc"}
  }

# ------------------------------
# START CS drill fields
# ------------------------------

  measure: drill_integrations_by_csm{
    drill_fields: [customer_success_manager.user_name, customer_success_manager.user_email, count_unique_integration_id]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: drill_organizations_by_csm{
    drill_fields: [customer_success_manager.user_name, customer_success_manager.user_email, organization_count]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: drill_integrations {
    drill_fields: [organization.company_name, organization_id, integration_id, type, status]
    hidden:yes
    sql: 1=1 ;;
  }

# ------------------------------
# END CS drill fields
# ------------------------------

}
