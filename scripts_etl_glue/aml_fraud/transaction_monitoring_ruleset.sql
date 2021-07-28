CREATE TABLE aml.transaction_monitoring_ruleset (
    id BIGSERIAL PRIMARY KEY,
    created_at TIMESTAMP NOT NULL,
    updated_at TIMESTAMP NOT NULL,
    type TEXT NOT NULL,
    rule TEXT NOT NULL,
    description TEXT NOT NULL,
    status TEXT NOT NULL
);

COMMENT ON TABLE aml.transaction_monitoring_ruleset IS 'Ruleset for transaction monitoring';
COMMENT ON COLUMN aml.transaction_monitoring_ruleset.id IS 'Unique identifer for each implemented rule';
COMMENT ON COLUMN aml.transaction_monitoring_ruleset.created_at  IS 'Timestamp of When rule was created';
COMMENT ON COLUMN aml.transaction_monitoring_ruleset.updated_at  IS 'Timestamp of when rule was updated';
COMMENT ON COLUMN aml.transaction_monitoring_ruleset.type IS 'Area rulset covers e.g. due diligence, topup';
COMMENT ON COLUMN aml.transaction_monitoring_ruleset.rule IS 'Rule overview';
COMMENT ON COLUMN aml.transaction_monitoring_ruleset.description IS 'Rule description';
COMMENT ON COLUMN aml.transaction_monitoring_ruleset.status IS 'Current status - active or inactive';

INSERT INTO aml.transaction_monitoring_ruleset VALUES (1, current_timestamp, current_timestamp, 'topup', 'Failed to verify external account 24h', 'When a Client fails to confirm their payment method (using the confirmation code) 3 times in 24h', 'active');
INSERT INTO aml.transaction_monitoring_ruleset VALUES (2, current_timestamp, current_timestamp, 'topup', 'Failed to verify external account all time', 'When a Client fails to confirm their payment method (using the confirmation code) 10 times all time', 'active');
INSERT INTO aml.transaction_monitoring_ruleset VALUES (3, current_timestamp, current_timestamp, 'topup', 'Multiple external top-up accounts 30 days', 'When a Client tops up using 5 or more unique accounts in 1 month (30 days)', 'active');
INSERT INTO aml.transaction_monitoring_ruleset VALUES (4, current_timestamp, current_timestamp, 'topup', 'Multiple external top-up accounts all time', 'When a Client tops up using 10 or more unique accounts all time', 'active');
INSERT INTO aml.transaction_monitoring_ruleset VALUES (5, current_timestamp, current_timestamp, 'transaction', 'Large payout transactions', 'When a Contractor makes a single payout of $25k or more', 'active');
INSERT INTO aml.transaction_monitoring_ruleset VALUES (6, current_timestamp, current_timestamp, 'transaction', 'Transactions to new high risk countries', 'When a Contractor makes a payment to a high risk country that was not previously doing so', 'active');
INSERT INTO aml.transaction_monitoring_ruleset VALUES (7, current_timestamp, current_timestamp, 'transaction', 'Transactions to new high risk currencies', 'When a Contractor makes a payment to a high risk currency that was not previously doing so', 'active');
INSERT INTO aml.transaction_monitoring_ruleset VALUES (8, current_timestamp, current_timestamp, 'transaction', 'Transactions to extreme risk countries', 'When a Contractor makes a payment to any extreme risk country', 'active');
INSERT INTO aml.transaction_monitoring_ruleset VALUES (9, current_timestamp, current_timestamp, 'transaction', 'Transactions to extreme risk currencies', 'When a Contractor makes a payment to any extreme risk currency', 'active');
INSERT INTO aml.transaction_monitoring_ruleset VALUES (10, current_timestamp, current_timestamp, 'transaction', 'Deel card transactions in extreme risk countries', 'When a Deel card transactions is made in any extreme risk country', 'active');
INSERT INTO aml.transaction_monitoring_ruleset VALUES (11, current_timestamp, current_timestamp, 'transaction', 'Deel card transactions in extreme risk currencies', 'When a Deel card transactions is made in any extreme risk currency', 'active');
INSERT INTO aml.transaction_monitoring_ruleset VALUES (12, current_timestamp, current_timestamp, 'due diligence', 'New high risk country contractor', 'When a client has a contractor in a high risk country that was not previously doing so', 'active');
INSERT INTO aml.transaction_monitoring_ruleset VALUES (13, current_timestamp, current_timestamp, 'due diligence', 'Clients and contractors in extreme risk countries', 'When client or contractor signs up from an extreme risk country', 'active');
INSERT INTO aml.transaction_monitoring_ruleset VALUES (14, current_timestamp, current_timestamp, 'due diligence', 'Change in aml related details', 'When a client or contractor changes aml related profile details', 'active');
INSERT INTO aml.transaction_monitoring_ruleset VALUES (15, current_timestamp, current_timestamp, 'due diligence', 'Change in aml related details before high activity', 'When a client or contractor changes aml related profile details and multiple (>=30) transactions are made', 'active');
INSERT INTO aml.transaction_monitoring_ruleset VALUES (16, current_timestamp, current_timestamp, 'payout', 'Multiple withdrawal methods 30 days', 'When a Contractor withdraws using 5 or more unique methods in 1 month (30 days)', 'active');
INSERT INTO aml.transaction_monitoring_ruleset VALUES (17, current_timestamp, current_timestamp, 'payout', 'Multiple withdrawal methods all time', 'When a Contractor withdraws using 10 or more unique methods all time', 'active');
INSERT INTO aml.transaction_monitoring_ruleset VALUES (18, current_timestamp, current_timestamp, 'transaction', 'High number of transactions in a short amount of time', 'When a user has more than 30 Deel transactions in a week', 'inactive');
INSERT INTO aml.transaction_monitoring_ruleset VALUES (19, current_timestamp, current_timestamp, 'transaction', 'Anomalous increase in overall transaction amount', 'Payin amount increases by max(50%, $250,000) in a month', 'active');
INSERT INTO aml.transaction_monitoring_ruleset VALUES (20, current_timestamp, current_timestamp, 'transaction', 'Anomalous increase in overall transaction volume', 'Payin volume increases by max(50%, 25) in a month', 'active');
INSERT INTO aml.transaction_monitoring_ruleset VALUES (21, current_timestamp, current_timestamp, 'transaction', 'Client pays a large amount but has low contractor diversity', 'Clients pays more than $30k per contractor in a month', 'active');
INSERT INTO aml.transaction_monitoring_ruleset VALUES (22, current_timestamp, current_timestamp, 'due diligence', 'High risk country contractor', 'When a client adds a contractor in a high risk country', 'active');
INSERT INTO aml.transaction_monitoring_ruleset VALUES (23, current_timestamp, current_timestamp, 'transaction', 'High risk country contractor payout', 'When a client has a contractor payout to a new high risk country', 'active');
INSERT INTO aml.transaction_monitoring_ruleset VALUES (24, current_timestamp, current_timestamp, 'transaction', 'High number of same transaction amounts in a short amount of time', 'When a user has more than 15 same Deel transaction amounts in a week', 'active');
