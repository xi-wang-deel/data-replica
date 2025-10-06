include: "../base/fact_ops_workbench_custom_fields.view.lkml"

view: +fact_ops_workbench_custom_fields {

##################
#---VIEW ADMIN---#
##################

## Owner: Bohdan Karasov
## Created date: 2024-05-03
## Updated date: 2024-05-03
## Description: This view stores information about Custom fields in the Workbench.


##################
#---PARAMETERS---#
##################

#{
#}

############
#---SETS---#
############

#{
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

##################################
#---FinCrime Custom DIMENSIONS---#
##################################

  dimension: fincrime_pass_flag {
    label: "FinCrime Pass Flag"
    group_label: "FinCrime"
    hidden: yes
    type: yesno
    sql: CASE
        WHEN ${custom_field_name} = 'FinCrime Review Status'
          AND ${custom_value} NOT IN ('Unsafe', 'Don''t Process - User Didn''t Respond')
        THEN true
        ELSE false
      END ;;
  }

  measure: fincrime_pass_count {
    label: "FinCrime Pass #"
    group_label: "FinCrime"
    type: count_distinct
    sql: ${task_id} ;;
    filters: [fincrime_pass_flag: "Yes"]
    drill_fields: [task_id]
    description: "Number of unique tasks that passed FinCrime review (not marked as Unsafe)"
    value_format_name: decimal_0
  }

  measure: fincrime_pass_rate {
    label: "FinCrime Pass %"
    group_label: "FinCrime"
    type: number
    value_format_name: percent_2
    sql: ${fincrime_pass_count} /
            nullif(COUNT(CASE WHEN ${custom_field_name} = 'FinCrime Review Status' THEN 1 END), 0);;
    drill_fields: [task_id]
    description: "Rate of tasks passing FinCrime review (not marked as Unsafe)"
  }

#}

#################
#--- MEASURES ---#
#################

#{

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

  }
