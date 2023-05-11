connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_payments_sorted/*.view.lkml"


################
#---EXPLORES---#
################

explore: sorted_subscription_history {
  group_label: "Sorted Stripe"
  label: "Sorted Stripe Subscription History"

  join: sorted_subscription_item {
    from: sorted_subscription_item
    type: left_outer
    ## note that the subscription history has no primary key as it includes the history of each subscription
    relationship: many_to_many
    sql_on: ${sorted_subscription_history.subscription_id} = ${sorted_subscription_item.subscription_id} ;;
  }

  join: sorted_plan {
    from: sorted_plan
    type: left_outer
    ## only 9 plans available at the time of writing
    relationship: many_to_one
    sql_on: ${sorted_subscription_item.plan_id} = ${sorted_plan.plan_id} ;;
  }

  join: sorted_invoice {
    from: sorted_invoice
    type: left_outer
    ## note that the subscription history has no primary key as it includes the history of each subscription
    relationship: many_to_many
    sql_on: ${sorted_subscription_history.subscription_id} = ${sorted_invoice.subscription_id} ;;
  }

  join: sorted_payment_intent {
    from: sorted_payment_intent
    type: left_outer
    ## there seems to be only one payment intent per invoice at the time of writing
    relationship: one_to_one
    sql_on: ${sorted_invoice.payment_intent_id} = ${sorted_payment_intent.payment_intent_id} ;;
  }
}

explore: sorted_activity_history {
  group_label: "Sorted Stripe"
  label: "Sorted Stripe Activity"
}

explore: de_sorted_activity {
  group_label: "Sorted Public"
  label: "DE Sorted Activity"
}

explore: sorted_tax_service_billing {
  group_label: "Sorted Public"
  label: "Sorted Tax Service Billing"

  join: sorted_business {
    from:  sorted_business
    type: left_outer
    relationship: many_to_one
    sql_on: ${sorted_tax_service_billing.business_id} = ${sorted_business.business_id} ;;
  }
}

explore: sorted_tax_registration {
  group_label: "Sorted Public"
  label: "Sorted Tax Registration"

  join: sorted_business {
    from:  sorted_business
    type: left_outer
    relationship: many_to_one
    sql_on: ${sorted_tax_registration.business_id} = ${sorted_business.business_id} ;;
  }
}

explore: sorted_expenses {
  group_label: "Sorted Public"
  label: "External Expenses"

  join: sorted_business {
    from:  sorted_business
    type: left_outer
    relationship: many_to_one
    sql_on: ${sorted_expenses.business_id} = ${sorted_business.business_id} ;;
  }

  join: sorted_auth_user {
    view_label: "Auth User"
    type: left_outer
    relationship: many_to_one
    sql_on: ${sorted_business.owning_user_id} = ${sorted_auth_user.auth_user_id} ;;
  }
}
