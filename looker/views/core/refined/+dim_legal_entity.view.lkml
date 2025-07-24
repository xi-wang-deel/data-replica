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
      sql: iff(try_to_number(left(${credit_score}, 1)) >= 0,
        case when left(${credit_score}, 1) = 0 then 'E'
             when left(${credit_score}, 1) <= 29 then 'D'
             when left(${credit_score}, 1) <= 50 then 'C'
             when left(${credit_score}, 1) <= 70 then 'B'
             when left(${credit_score}, 1) <= 100 then 'A' end, upper(left(${credit_score}, 1))) ;;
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
