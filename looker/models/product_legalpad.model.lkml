connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_admin/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_mobility/*.view.lkml"
include: "../views/dbt_product_legalpad/*.view.lkml"
include: "../views/dbt_sales_legalpad/*.view.lkml"
include: "../views/dbt_emails/*.view.lkml"
include: "../views/dbt_eor/*.view.lkml"

################
#---EXPLORES---#
################

explore: legalpad_product_full_user_questionnaires {
  label: "Legalpad Product Cases"
  join: legalpad_product_questionnaire_comments {
    from: legalpad_product_questionnaire_comments
    type: left_outer
    relationship: one_to_many
    sql_on: ${legalpad_product_full_user_questionnaires.answer_id} = ${legalpad_product_questionnaire_comments.answer_id} ;;
  }

  join: legalpad_product_questionnaire_progress {
    from: legalpad_product_questionnaire_progress
    type: left_outer
    relationship: one_to_one
    sql_on: ${legalpad_product_full_user_questionnaires.case_id} = ${legalpad_product_questionnaire_progress.case_id} ;;
  }
}
