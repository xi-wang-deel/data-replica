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

  dimension: is_fx_cash_pooling_account {
    type: yesno
    group_label: "Notional Pool"
    description: "Checks if financial accounts is part of FX cash pooling group. FX cash pooling are accounts with lower debit rates"
    sql:${financial_account_id} in (5547) ;;
    }
  dimension: notional_pool_financial_accounts {
    type: string
    group_label: "Notional Pool"
    group_item_label: "Financial Account ID"
    description: "Financial account id ajustment for notional pool FX Cash pooling accounts"
    sql:
      iff(${financial_account_id} = 5547, 3557, ${financial_account_id}) ;;
  }
  dimension: notional_pool_name {
    type: string
    group_label: "Notional Pool"
    group_item_label: "Name"
    description: "Financial account name ajustment for notional pool FX Cash pooling accounts"
    sql:
      iff(${financial_account_id} = 5547, 'JPM Lux - USD - Deel Inc - Cash Pooling - 3557', ${name}) ;;
  }

  dimension: is_finance_analytics_tracked {
    type: yesno
    group_label: " Booleans"
    description: " Temporary field. Exclude financial accounts the finance analytics team is not tracking."
    sql:
      case
        when ${financial_account_id} in (1302, 3107, 8140, 2285) then false
        when ${name} like 'ALVIERE - USD - Subledger%' then false
        when ${name} like 'GoCardless%' then false
        else true
      end;;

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
