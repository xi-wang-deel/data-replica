include: "../base/dim_legal_entity.view.lkml"

view: +dim_legal_entity {


##################
#---VIEW ADMIN---#
##################

#{

## Owner: Bohdan Karasov ;;
## Created date: 24/07/25 ;;
## Description:' The derived view for dim_legal_entity';;

#}


#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

    dimension: credit_score_cleaned {
      type: string
      sql: iff(try_to_number(${credit_score}) >= 0,
        case when ${credit_score} = 0 then 'E'
             when ${credit_score} <= 29 then 'D'
             when ${credit_score} <= 50 then 'C'
             when ${credit_score} <= 70 then 'B'
             when ${credit_score} > 70 then 'A' end, upper(left(${credit_score}, 1))) ;;
      description: "Cleaning credit score values based on attribution rules from CreditSafe."
    }

#}

##################
#--- MEASURES ---#
##################

#{

#}


#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}
  }
