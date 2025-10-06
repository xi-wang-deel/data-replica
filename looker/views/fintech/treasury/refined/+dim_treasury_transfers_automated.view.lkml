include: "../base/dim_treasury_transfers_automated.view.lkml"

view: +dim_treasury_transfers_automated {

##################
#---VIEW ADMIN---#
##################

## Owner: Antonin Janmot
## Created date: 2024-10-24
## Updated date: 2024-10-24


##################
#---PARAMETERS---#
##################

#{
#}

############
#---SETS---#
############

#{
  set: detail {
    fields: [
        transfers_id,
        is_transfer_automated,
        is_eor_gp_payout_account,
        is_ic_payout_account,
        is_transfer_after_mapping,
        is_transfer_automated,
        has_transfers_executed_in_last_3_months,
        is_eligibile_transfer_automated,
        is_transfer_eligibile,
        mapping_created_time
    ]
  }
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{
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
