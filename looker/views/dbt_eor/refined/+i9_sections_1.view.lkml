include: "/looker/views/dbt_eor/base/i9_sections_1.view.lkml"


view: +i9_sections_1 {


##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:15/10/24;;
## Updated date:15/10/24;;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [

    ]
  }

#}


##################
#---PARAMETERS---#
##################

#{

#}


#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

  dimension: hours_from_i9_start_to_approval {
    type: number
    sql: datediff('hours', ${i9_sections_1.created_raw}, ${i9_sections_2.approved_raw});;
    description: "How long it takes for the client to be I9 verified from section 1 start to section 2 approval"
  }

  dimension: hours_from_section1_start_to_approval {
    type: number
    sql: datediff('hours', ${i9_sections_1.created_raw}, ${i9_sections_1.approved_raw});;
    description: "How long it takes for the client to be I9 verified from section 1 start to section 1 approval"
  }

  dimension: hours_from_section2_start_to_approval {
    type: number
    sql: datediff('hours', ${i9_sections_2.created_raw}, ${i9_sections_2.approved_raw});;
    description: "How long it takes for the client to be I9 verified from section 2 start to section 2 approval"
  }

  dimension: hours_from_contract_creation_to_section1_approval {
    type: number
    sql: datediff('hours', ${i9_sections_1.contract_created_raw}, ${i9_sections_1.approved_raw});;
    description: "How long it takes for the client to be I9 verified from contract creation to section 1 approval"
  }

  dimension: hours_from_contract_creation_to_approval {
    type: number
    sql: datediff('hours', ${i9_sections_1.contract_created_raw}, ${i9_sections_2.approved_raw});;
    description: "How long it takes for the client to be I9 verified from contract creation to section 2 approval"
  }

  dimension: hours_from_contract_start_to_section1_approval {
    type: number
    sql: datediff('hours', ${i9_sections_1.contract_start_raw}, ${i9_sections_1.approved_raw});;
    description: "How long it takes for the client to be I9 verified from contract start to section 1 approval"
  }

  dimension: hours_from_contract_start_to_approval {
    type: number
    sql: datediff('hours', ${i9_sections_1.contract_start_raw}, ${i9_sections_2.approved_raw});;
    description: "How long it takes for the client to be I9 verified from contract start to section 2 approval"
  }

  dimension: contract_start_compliance {
    type: yesno
    sql: ${hours_from_contract_start_to_approval} < 72;;
    description: "Did the check take less than 3 days to be performed from contract start date"
  }

  dimension: contract_creation_compliance {
    type: yesno
    sql: ${hours_from_contract_creation_to_approval} < 72;;
    description: "Did the check take less than 3 days to be performed from contract creation"
  }

  dimension: sections_compliance {
    type: yesno
    sql: ${hours_from_i9_start_to_approval} < 72;;
    description: "Did the check take less than 3 days to be performed from section 1 start"
  }

#}

#################
#--- MEASURES ---#
#################

#{

  measure: count {
    type: count
    drill_fields: [detail*]
  }

  measure: section1_submissions {
    type: count_distinct
    sql: ${i9_sections_1.id};;
    drill_fields: [detail*]
  }

  measure: section2_submissions {
    type: count_distinct
    sql: ${i9_sections_2.id};;
    drill_fields: [detail*]
  }

  measure: section1_approvals {
    type: count_distinct
    sql: case when ${i9_sections_1.approved_date} is not null then ${i9_sections_1.id} end;;
    drill_fields: [detail*]
  }

  measure: section2_approvals {
    type: count_distinct
    sql: case when ${i9_sections_2.approved_date} is not null then ${i9_sections_2.id} end;;
    drill_fields: [detail*]
  }

  measure: section1_rejections {
    type: count_distinct
    sql: case when ${i9_sections_1.rejected_date} is not null then ${i9_sections_1.id} end;;
    drill_fields: [detail*]
  }

  measure: section2_rejections {
    type: count_distinct
    sql: case when ${i9_sections_2.rejected_date} is not null then ${i9_sections_2.id} end;;
    drill_fields: [detail*]
  }

  measure: number_contract_start_compliant_submissions {
    type: count_distinct
    sql: case when ${contract_start_compliance} then ${i9_sections_1.id} end;;
    drill_fields: [detail*]
  }

  measure: number_contract_creation_compliant_submissions {
    type: count_distinct
    sql: case when ${contract_creation_compliance} then ${i9_sections_1.id} end;;
    drill_fields: [detail*]
  }

  measure: number_section_compliant_submissions {
    type: count_distinct
    sql: case when ${sections_compliance} then ${i9_sections_1.id} end;;
    drill_fields: [detail*]
  }

  measure: avg_hours_from_i9_start_to_approval {
    type: average
    sql: ${hours_from_i9_start_to_approval};;
    value_format_name: decimal_0
    drill_fields: [detail*]
    description: "How long it takes for the client to be I9 verified from section 1 start to section 2 approval on average"
  }

  measure: avg_hours_from_section1_start_to_approval {
    type: average
    sql: ${hours_from_section1_start_to_approval};;
    value_format_name: decimal_0
    drill_fields: [detail*]
    description: "How long it takes for the client to be I9 verified from section 1 start to section 1 approval on average"
  }

  measure: avg_hours_from_section2_start_to_approval {
    type: average
    sql: ${hours_from_section2_start_to_approval};;
    value_format_name: decimal_0
    drill_fields: [detail*]
    description: "How long it takes for the client to be I9 verified from section 2 start to section 2 approval on average"
  }

  measure: avg_hours_from_i9_start_to_approval {
    type: average
    sql: ${hours_from_i9_start_to_approval};;
    value_format_name: decimal_0
    drill_fields: [detail*]
    description: "How long it takes for the client to be I9 verified from section 1 start to section 2 approval on average"
  }

  measure: avg_hours_from_contract_creation_to_section1_approval {
    type: average
    sql: ${hours_from_contract_creation_to_section1_approval};;
    value_format_name: decimal_0
    drill_fields: [detail*]
    description: "How long it takes for the client to be I9 verified from contract creation to section 1 approval on average"
  }

  measure: avg_hours_from_contract_creation_to_approval {
    type: average
    sql: ${hours_from_contract_creation_to_approval};;
    value_format_name: decimal_0
    drill_fields: [detail*]
    description: "How long it takes for the client to be I9 verified from contract creation on average"
  }

  measure: avg_hours_from_contract_start_to_section1_approval {
    type: average
    sql: ${hours_from_contract_start_to_section1_approval};;
    value_format_name: decimal_0
    drill_fields: [detail*]
    description: "How long it takes for the client to be I9 verified from contract start to section 1 approval on average"
  }

  measure: avg_hours_from_contract_start_to_approval {
    type: average
    sql: ${hours_from_contract_start_to_approval};;
    value_format_name: decimal_0
    drill_fields: [detail*]
    description: "How long it takes for the client to be I9 verified from contract start on average"
  }


#}

}
