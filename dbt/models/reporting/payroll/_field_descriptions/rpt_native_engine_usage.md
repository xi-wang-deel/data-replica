# rpt_native_engine_usage

{% docs rpt_native_engine_usage__payroll_event_id %}
ID of the payroll event from the employment schema
{% enddocs %}

{% docs rpt_native_engine_usage__payroll_legal_entity_id %}
Reference to public.legalEntities.
For GP contracts, this is the client_legal_entity_id. 
For EOR contracts, this is the eor_legal_entity_id
{% enddocs %}

{% docs rpt_native_engine_usage__date %}
The date value
{% enddocs %}

{% docs rpt_native_engine_usage__experience_type %}
Identifies the type of experience (GP or EOR) these settings refer to
{% enddocs %}

{% docs rpt_native_engine_usage__has_contract_onboarded_dl_automation %}
TRUE if the cycle has any contract onboarded with PAYSPACE integration
{% enddocs %}

{% docs rpt_native_engine_usage__has_data_update_dl_automation %}
TRUE if the cycle has a data update through integration
{% enddocs %}

{% docs rpt_native_engine_usage__has_payslip_retrieval_dl_automation %}
TRUE if the cycle has payslip retrieval with Deel Local (PAYSPACE)          
{% enddocs %}


{% docs rpt_native_engine_usage__has_rtp_sync_dl_automation %}
TRUE if the cycle has a real time payroll sync automation
{% enddocs %}

{% docs rpt_native_engine_usage__payroll_event_type %}
The type of payroll (regular, off cycle, etc...)
{% enddocs %}

{% docs rpt_native_engine_usage__unique_key %}
Table unique key
{% enddocs %}

{% docs rpt_native_engine_usage__cycle_end_date %}
Cycle end date
{% enddocs %}

{% docs rpt_native_engine_usage__cycle_start_date %}
Cycle start date
{% enddocs %}

{% docs rpt_native_engine_usage__has_g2n_retrieval_dl_automation %}
TRUE if the cycle has g2n retrieval with Deel Local (PAYSPACE)
{% enddocs %}

{% docs rpt_native_engine_usage__cnt_total_contracts_onboarded %}
Number of total contracts onboarded
{% enddocs %}

{% docs rpt_native_engine_usage__cnt_dl_contracts_onboarded %}
Number of contracts onboarded through DL (PAYSPACE)
{% enddocs %}

{% docs rpt_native_engine_usage__cnt_total_data_logs %}
Total number of data logs changed
{% enddocs %}

{% docs rpt_native_engine_usage__cnt_dl_data_logs %}
Number of data logs that have been changed through DL (PAYSPACE)
{% enddocs %}

{% docs rpt_native_engine_usage__cnt_success_dl_g2n_retrieved %}
Number of G2N successfully retrieved through DL (PAYSPACE)
{% enddocs %}

{% docs rpt_native_engine_usage__cnt_dl_g2n_retrieved %}
Total number of attempts to retrieve G2N with DL (PAYSPACE)
{% enddocs %}

{% docs rpt_native_engine_usage__vendor %}
Vendor Name for the payroll cycle
{% enddocs %}

{% docs rpt_native_engine_usage__cnt_total_rtp_sync %}
Total number of rtp syncs
{% enddocs %}

{% docs rpt_native_engine_usage__cnt_success_rtp_sync %}
Total number of successful rtp syncs
{% enddocs %}

{% docs rpt_native_engine_usage__cnt_total_employee_sync %}
Total number of employee syncs
{% enddocs %}

{% docs rpt_native_engine_usage__cnt_dl_employee_sync %}
Total number of successful employee syncs
{% enddocs %}

{% docs rpt_native_engine_usage__has_employee_sync_integration_automation %}
TRUE If the cycle has complete automation for employee sync through deel local (PAYSPACE)
{% enddocs %}

{% docs rpt_native_engine_usage__cnt_dl_payslips %}
Number of payslips retrieved with deel local (PAYSPACE)
{% enddocs %}