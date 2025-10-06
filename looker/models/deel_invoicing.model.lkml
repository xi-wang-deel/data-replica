connection: "snowflake_analytics"

# Source schema includes
include: "/looker/views/fintech/payments/invoices/base/dim_external_invoices.view.lkml"

# Specific other schemas includes, order alphabetically
include: "/looker/views/contracts/sorted/base/*sorted_business.view.lkml"
include: "/looker/views/core/utilities/*/*dim_country.view.lkml"


#case sensistivity
case_sensitive: no

################
#---EXPLORES---#
################

explore: dim_external_invoices {
  label: "External Invoices"
  view_label: "» External Invoices"
    join: sorted_business {
    view_label: "Issuing Contractor/Business"
    type: left_outer
    relationship: many_to_one
    sql_on: COALESCE(${dim_external_invoices.issuer_id}, ${dim_external_invoices.business_id}) = ${sorted_business.business_id} ;;
  }
    join: dim_country {
    view_label: "Issuer Country"
    type: left_outer
    relationship: one_to_one
    sql_on: ${sorted_business.country_code} = ${dim_country.alpha_2} ;;
  }
}
