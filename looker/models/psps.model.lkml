connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_psps/*.view.lkml"

################
#---EXPLORES---#
################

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
