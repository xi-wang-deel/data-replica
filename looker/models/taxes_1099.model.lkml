connection: "snowflake_analytics"

include: "../views/dbt_tax_forms/*.view.lkml"                # include all views in the views/ folder in this project
include: "../views/DBT/*.view.lkml"



explore: 1099_legal_entities {
  label: "Tax 1099"
  join: 1099_tax_forms {
    from: 1099_tax_forms
    type: left_outer
    sql_on: ${1099_tax_forms.legal_entity_id} = ${1099_legal_entities.legal_entity_id} ;;
    relationship: one_to_many
  }



}
