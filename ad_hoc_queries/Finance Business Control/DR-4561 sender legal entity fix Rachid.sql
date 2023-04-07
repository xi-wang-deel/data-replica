select SENDER_LEGAL_ENTITY_ID, ee.LEGALENTITYID
from raw.DEEL_PUBLIC.INVOICE inv
left join raw.DEEL_PUBLIC.CONTRACT ct on ct.id = inv.CONTRACT_ID
left join raw.DEEL_PUBLIC.EORCONTRACTS ec on ec.CONTRACTID = ct.id
left join raw.DEEL_PUBLIC.EORS ee on ee.ID = ec.EORID
where inv.id in (1491442, 2137959, 4051115);

/*
SHOULD BE (what we see on the invoice):
- 2137959 - Deel France
- 1491442 - Bouaziz Partners
- 4051115 - Deel Inc
*/
select inv.id, inv.sender_legal_entity_id, ee."LegalEntityId", le.name
from invoice inv
left join contract c on c.id = inv.contract_id
left join "EORContracts" ec on ec."ContractId" = c.id
left join "EORs" ee on ee.id = ec."EORId"
left join "LegalEntities" le on le.id = coalesce(inv.sender_legal_entity_id, ee."LegalEntityId")
where inv.id in (1491442, 2137959, 4051115);

select * from "LegalEntities" where id in