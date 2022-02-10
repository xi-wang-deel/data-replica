connection: "snowflake_analytics"

include: "../views/DBT/*.view.lkml"
include: "../views/DBT_POSTGRES_RDS/*.view.lkml"

include: "../views/DBT_PSPS/*.view.lkml"

explore: fact_stripe_charges {
  label: "Stripe Charges"
  join: stripe_disputes {
    from:  fact_stripe_disputes
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_stripe_charges.stripe_charge_id} = ${stripe_disputes.stripe_charge_id} ;;
  }
  join: stripe_payment_methods {
    from: fact_stripe_payment_methods
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_stripe_charges.stripe_payment_method_id} = ${stripe_payment_methods.stripe_payment_method_id} ;;
  }
}
