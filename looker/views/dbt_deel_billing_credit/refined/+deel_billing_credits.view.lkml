include: "/looker/views/dbt_deel_billing_credit/base/deel_billing_credits.view.lkml"

view: +deel_billing_credits {

##################
#----CORE MEASURES----#
##################

  measure: sum_credit_amount {
    type: sum
    sql: ${TABLE}.credit_amount ;;
    description: "The sum of Deel Billing Credits issued"
    drill_fields: [organization_name,credit_owner,granted_reason]
    value_format_name: currency_value_format
  }

}
