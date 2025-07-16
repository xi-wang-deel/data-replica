include: "../base/fincrime_risk_scoring_contractor.view.lkml"

view:  +fincrime_risk_scoring_contractor {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_machine_learning.fincrime_risk_scoring_contractor
    -- if prod -- analytics.dbt_machine_learning.fincrime_risk_scoring_contractor
    ;;

##################
#---VIEW ADMIN---#
##################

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

##################
#---DIMENSIONS---#
##################

#{
  dimension: risk_level {
    type: string
    sql: CASE
       WHEN ${normalized_risk_score} >= 0.9 THEN 'High'
       WHEN ${normalized_risk_score} >= 0.6 THEN 'Medium'
       ELSE 'Low'
     END ;;
    description: "Groups normalized risk scores into High, Medium, or Low categories."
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
