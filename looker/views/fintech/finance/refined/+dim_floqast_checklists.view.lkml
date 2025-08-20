include: "../base/dim_floqast_checklists.view.lkml"

view: +dim_floqast_checklists {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'Antonin Janmot' ;;
## Created date:2025/08/12;;
## Updated date:2025/08/12;;
## Description:'';;

#}

##################
#---PARAMETERS---#
##################

############
#---SETS---#
############

  set: detail {
    fields: [
        floqast_checklist_id,
        entity_id,
        template_id,
        folder_id,
        description,
        _audit_created_by,
        tags,
        has_reviewer_signature,
        has_preparer_signature,
        has_reviewer_assigned,
        has_preparer_assigned,
        has_both_signature,
        signature_status,
        folder_name,
        entity_name,
        workflow_name,
        period_date,
        period_json,
        folder_json,
        signatures_json
    ]
  }

#########################
#---CUSTOM DIMENSIONS---#
#########################

#################
#--- MEASURES ---#
#################

    measure: count_checklists {
      type: count_distinct
      sql: ${floqast_checklist_id} ;;
      value_format_name: decimal_0
      description: "Count of checklists"
      drill_fields: [detail*]
    }

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

}