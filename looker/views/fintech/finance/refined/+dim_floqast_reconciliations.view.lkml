include: "../base/dim_floqast_reconciliations.view.lkml"

view: +dim_floqast_reconciliations {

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
        floqast_reconciliation_id,
        template_id,
        folder_id,
        name,
        currency_code,
        tags,
        accounts,
        type,
        folder_name,
        entity_name,
        workflow_name,
        journal_source,
        _audit_created_by,
        gl_balance,
        has_reviewer_assigned,
        has_preparer_assigned,
        has_reviewer_signature,
        has_preparer_signature,
        has_both_signature,
        signature_status,
        period_date,
        _audit_created_date,
        currency_json,
        folder_json,
        gl_json,
        signatures_json,
        period_json,
        entity_json
    ]
  }

#########################
#---CUSTOM DIMENSIONS---#
#########################

#################
#--- MEASURES ---#
#################

    measure: count_reconciliations {
      type: count_distinct
      sql: ${floqast_reconciliation_id} ;;
      value_format_name: decimal_0
      description: "Count of checklists"
      drill_fields: [detail*]
    }

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

}