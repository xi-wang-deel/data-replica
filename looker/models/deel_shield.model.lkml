connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_deel_shield/*.view.lkml"


################
#---EXPLORES---#
################


explore: shield_contracts {
  label: "Shield Contracts"
  view_label: "Shield Contracts"

  join: deel_wav_review_requests {
    view_label: "Wav Review Requests"
    type: left_outer
    relationship: one_to_one
    sql_on: ${shield_contracts.contract_id} = ${deel_wav_review_requests.contract_id} ;;
    }
}
