connection: "snowflake_analytics"

# Source schema includes

include: "/looker/views/_deprecated_views/mobility/legalpad/*/*legalpad_product_full_user_questionnaires.view.lkml"
include: "/looker/views/_deprecated_views/mobility/legalpad/*/*legalpad_product_questionnaire_comments.view.lkml"
include: "/looker/views/_deprecated_views/mobility/legalpad/*/*legalpad_product_cases.view.lkml"

# Specific other schemas includes, order alphabetically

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

  join: legalpad_product_cases {
    from: legalpad_product_cases
    type: left_outer
    relationship: many_to_one
    sql_on: ${legalpad_product_full_user_questionnaires.questionnaire_id} = ${legalpad_product_cases.questionnaire_id} ;;
  }
}
