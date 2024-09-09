
-- CONTRACT CHANGE REQUESTS

{% docs deel_eor_experience_contract_change_requests__contract_change_request_id %}
Primary key
{% enddocs %}

{% docs deel_eor_experience__contract_change_requests__amendment_flow_id %}
Amendment flow created for the change request
{% enddocs %}

{% docs deel_eor_experience__contract_change_requests__eor_contract_id %}
EOR Contract ID
{% enddocs %}

{% docs deel_eor_experience__contract_change_requests__redline_request_id %}
Contract redline request created for the change request
{% enddocs %}

{% docs deel_eor_experience__contract_change_requests__confirmed_by_client_profile_id %}
Profile id of client who confirmed change request
{% enddocs %}

{% docs deel_eor_experience__contract_change_requests__created_by_client_profile_id %}
Profile id of client who requested change request
{% enddocs %}

{% docs deel_eor_experience__contract_change_requests__client_confirm_signature %}
Client name confirming/signing change request
{% enddocs %}

{% docs deel_eor_experience__contract_change_requests__change_reasons %}
It does temp storage of change reasons, change reason tracking works based on the transaction id which activates them, 
so we have to do temp storage of the change reasons until amendment activation
{% enddocs %}

{% docs deel_eor_experience__contract_change_requests__note_to_employee %}
Note that is visible to both worker and client about the amendment
{% enddocs %}

{% docs deel_eor_experience__contract_change_requests__amendment_approval_invitee_id %}
Profile ID of the colleague in the client company who was invited to review the amendment
{% enddocs %}

{% docs deel_eor_experience__contract_change_requests__amendment_approval_inviter_id %}
Profile ID of client POC who invited a colleague to review the amendment
{% enddocs %}

{% docs deel_eor_experience__contract_change_requests__amendment_approval_invited_at %}
Timestamp when amendment_approval_inviter invited the amendment_approval_invitee to review the amendment
{% enddocs %}
