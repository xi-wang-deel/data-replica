include: "/looker/views/dbt_product/integrations/base/fact_integrations_activity.view.lkml"
view: +fact_integrations_activity {

  dimension: primary_key {
    type: string
    sql: concat(${date_date},${integration_surrogate_key}) ;;
    primary_key: yes
    hidden: yes
  }

  measure: organization_count {
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [organization.account_name, organization.csm, organization.csm_tier, organization.organization_admin_emails, integration_id, type, status]
  }

}
