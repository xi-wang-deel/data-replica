include: "/looker/views/dbt_product/base/worker_document_requirements.view.lkml"
view: +worker_document_requirements {

##################
#------SETS------#
##################

#{
  set: requirement_set {
    fields:[worker_document_requirement_id, name, is_required, created_date, document_type]
  }

#}

#######################
#  CUSTOM DIMENSIONS  #
#######################

#{


#}

#######################
#  CUSTOM MEASURES  #
#######################

  measure: count {
    type: count
    drill_fields: [requirement_set*]
  }

  measure: total_uploaded_documents{
    type: sum
    sql: ${total_uploaded_files} ;;
    drill_fields: [requirement_set*]
  }

  measure: number_organizations{
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [requirement_set*]
  }

  measure: total_worker_signatures {
    type: sum
    sql: ${number_worker_signatures} ;;
    drill_fields: [requirement_set*]
  }

  measure: number_nda_signatures {
    type: sum
    sql: ${number_worker_signatures};;
    filters: [deel_template_type: "NDA"]
    drill_fields: [requirement_set*]
  }

  measure: number_dpa_signatures {
    type: sum
    sql: ${number_worker_signatures};;
    drill_fields: [requirement_set*]
    filters: [deel_template_type: "DPA"]
  }

  measure: number_ndas {
    type: count_distinct
    sql: ${worker_document_requirement_id};;
    filters: [deel_template_type: "NDA"]
    drill_fields: [requirement_set*]
  }

  measure: number_dpas {
    type: count_distinct
    sql: ${worker_document_requirement_id};;
    filters: [deel_template_type: "DPA"]
    drill_fields: [requirement_set*]
  }

  measure: number_nda_organizations {
    type: count_distinct
    sql: ${organization_id};;
    filters: [deel_template_type: "NDA"]
    drill_fields: [requirement_set*]
  }

  measure: number_dpa_organizations {
    type: count_distinct
    sql: ${organization_id};;
    filters: [deel_template_type: "DPA"]
    drill_fields: [requirement_set*]
  }

  measure: number_signed_ndas {
    type: count_distinct
    sql: case when ${has_worker_signature} then ${worker_document_requirement_id} end;;
    filters: [deel_template_type: "NDA"]
    drill_fields: [requirement_set*]
  }

  measure: number_signed_dpas {
    type: count_distinct
    sql: case when ${has_worker_signature} then ${worker_document_requirement_id} end;;
    filters: [deel_template_type: "DPA"]
    drill_fields: [requirement_set*]
  }

}
