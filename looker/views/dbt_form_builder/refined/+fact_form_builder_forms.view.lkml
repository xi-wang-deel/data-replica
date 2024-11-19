include: "/looker/views/dbt_form_builder/base/fact_form_builder_forms.view.lkml"
view: +fact_form_builder_forms {

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [form_id,
      created_at_date,
      organization_public_id,
      creator_profile_public_id]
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

#{

  measure: number_forms {
    type: count_distinct
    sql: ${form_id};;
    drill_fields: [detail*]
    description: "Measure for the number of created forms"
  }

  measure: number_active_forms {
    type: count_distinct
    sql: case when ${status} = 'ACTIVE' then ${form_id} end;;
    drill_fields: [detail*]
    description: "Measure for the number of active forms"
  }

  measure: number_revision_forms {
    type: count_distinct
    sql: case when ${has_revision} then ${form_id} end;;
    drill_fields: [detail*]
    description: "Measure for the number of forms with a revision"
  }

  measure: number_submission_forms {
    type: count_distinct
    sql: case when ${has_submission} then ${form_id} end;;
    drill_fields: [detail*]
    description: "Measure for the number of forms with a submission"
  }

  measure: total_revisions{
    type: sum
    sql: ${number_revisions} ;;
    drill_fields: [detail*]
    description: "Measure for the number of revisions done on forms"
  }

  measure: total_submissions{
    type: sum
    sql: ${number_submissions} ;;
    drill_fields: [detail*]
    description: "Measure for the number of submissions done on forms"
  }

  measure: pctg_active_forms{
    sql: div0(${number_active_forms}, ${number_forms}) ;;
    value_format_name: percent_0
    drill_fields: [detail*]
    description: "Measure for the number of submissions done on forms"
  }
}
