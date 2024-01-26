include: "/looker/views/dbt_treasury/base/dim_treasury_account.view.lkml"

view: +dim_treasury_account {

##################
#---VIEW ADMIN---#
##################

## Owner: Henrique Akio
## Created date: 2024-01-24
## Updated date: 2024-01-24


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
  dimension: is_investment_account {
    type: yesno
    sql: iff(${account_use} in ('Investment - Long term', 'Investment - Short term', 'Corporate Account'), true, false) ;;
    description: "Custom definition for TMS to exclude investment accounts"
  }

  ##temporary grouping, to be moved to dbt once validated
  dimension: account_use_category_1 {
    type: string
    sql: case
          when ${account_use} in ('Investment - Short term', 'Investment - Long term', 'Corporate Account')
            then 'Investment'
          when ${account_use} in ('Pay In - Subsidiary', 'Pay In - LegalPad', 'Pay In - Deel Inc')
            then 'Pay In'
          when ${account_use} in ('Pay Out - Taxes & Expenses', 'Pay Out - GP', 'Pay Out - EOR', 'Pay Out - Contractors')
            then 'Pay Out'
          else 'Others'
        end ;;
  }

  dimension: account_use_category_2 {
    type: string
    sql: case
          when ${account_use} in ('Pay In - Deel Inc')
            then 'EoR Pay In'
          when ${account_use} in ('Pay In - Subsidiary', 'Pay In - LegalPad')
            then 'Other Pay In'
          when ${account_use} in ('Pay Out - Taxes & Expenses', 'Pay Out - EOR')
            then 'EoR Pay Out'
          when ${account_use} in ('Pay Out - Contractors')
            then 'Contractor Pay Out'
          when ${account_use} in ('Pay Out - GP')
            then 'Deel Internal Pay Out'
          else 'Others'
        end ;;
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
