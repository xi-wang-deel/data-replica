import unittest

from unittest.mock import patch

from deel_custom_packages.hooks.services.estuary.estuary_slack_connector_management_hook import (
    EstuarySlackConnectorManagementHook
)

from deel_custom_packages.hooks.services.slack.slack_sdk_hook import (
    SlackSDKHook
)

from deel_custom_packages.hooks.estuary_flow_hook import (
    EstuaryFlowHook
)


class TestEstuarySlackConnectorManagementHook(unittest.TestCase):
    """
    Deel EstuarySlackConnectorManagementHook Unit Test Class
    """

    def setUp(self):
        self.estuary_management_hook = EstuarySlackConnectorManagementHook(
            estuary_connector_name="test_connector",
            slack_app_token="xoxb-test-token",
            slack_app_signing_secret="some-signing-secret"
        )

    def fixture_slack_api_user_conversations_data_without_cursor(self) -> dict:
        return [
            {
                "id": "channel-id-1",
                "created": 1684936053,
                "creator": "U1234455",
                "is_org_shared": False,
                "is_im": False,
                "context_team_id": "T221124214",
                "updated": 1750709107482,
                "name": "some-channel-name-1",
                "name_normalized": "some-channel-name-1",
                "is_channel": True,
                "is_group": False,
                "is_mpim": False,
                "is_private": False,
                "is_archived": False,
                "is_general": False,
                "is_shared": True,
                "is_ext_shared": True,
                "unlinked": 0,
                "is_pending_ext_shared": False,
                "pending_shared": [],
                "parent_conversation": None,
                "conversation_host_id": "E141242144214",
                "purpose": {
                    "value": "",
                    "creator": "U1424214214214",
                    "last_set": 1744814301
                },
                "topic": {
                    "value": "",
                    "creator": "",
                    "last_set": 0
                },
                "pending_connected_team_ids": [],
                "is_global_shared": False,
                "is_org_default": False,
                "is_org_mandatory": False,
                "properties": {
                    "canvas": {
                        "file_id": "F1424421421421",
                        "is_empty": True,
                        "quip_thread_id": "K142421421421",
                        "is_migrated": True
                    },
                    "meeting_notes": {
                        "file_id": "F1414214214"
                    },
                    "tabs": [
                        {
                            "type": "files",
                            "label": "",
                            "id": "files"
                        },
                        {
                            "id": "C124214214214",
                            "type": "folder",
                            "label": ""
                        },
                        {
                            "label": "Canvas",
                            "type": "channel_canvas",
                            "is_disabled": True,
                            "id": "channel_canvas"
                        }
                    ],
                    "tabz": [
                        {
                            "type": "files"
                        },
                        {
                            "id": "C1421421421421",
                            "type": "folder"
                        },
                        {
                            "label": "Canvas",
                            "type": "channel_canvas",
                            "is_disabled": True
                        }
                    ]
                },
                "is_moved": 1,
                "previous_names": []
            },
            {
                "id": "channel-id-2",
                "created": 1693969096,
                "creator": "U124214124",
                "is_org_shared": False,
                "is_im": False,
                "context_team_id": "T124124214214",
                "updated": 1747499029331,
                "name": "some-channel-name-2",
                "name_normalized": "some-channel-name-2",
                "is_channel": True,
                "is_group": False,
                "is_mpim": False,
                "is_private": False,
                "is_archived": False,
                "is_general": False,
                "is_shared": True,
                "is_ext_shared": True,
                "unlinked": 0,
                "is_pending_ext_shared": False,
                "pending_shared": [],
                "parent_conversation": None,
                "conversation_host_id": "E12421421421",
                "purpose": {
                    "value": "",
                    "creator": "",
                    "last_set": 0
                },
                "topic": {
                    "value": "",
                    "creator": "",
                    "last_set": 0
                },
                "pending_connected_team_ids": [],
                "is_global_shared": False,
                "is_org_default": False,
                "is_org_mandatory": False,
                "properties": {
                    "is_dormant": True
                },
                "is_moved": 1,
                "previous_names": []
            }
        ]

    def fixture_slack_api_user_conversations_empty_response(self) -> dict:
        return []

    def fixture_estuary_cli_slack_connector_response(self) -> dict:
        return {
            "deel/prod/source/slack/data/deel_external/source-slack": {
                "autoDiscover": {
                    "addNewBindings": True,
                    "evolveIncompatibleCollections": True
                },
                "endpoint": {
                    "connector": {
                        "image": "ghcr.io/estuary/source-slack:v2",
                        "config": {
                            "channel_filter": ['some-channel-name-2', 'some-channel-name-1'],
                            "credentials": {
                                "api_token_sops": "some-api-token",
                                "option_title": "API Token Credentials"
                            },
                            "join_channels": False,
                            "lookback_window": 240,
                            "start_date": "2025-01-01T00:00:00Z",
                            "sops": None
                        }
                    }
                },
                "bindings": [
                    {
                        "resource": {
                            "_meta": {
                                "path": [
                                    "channel_members"
                                ]
                            },
                            "cursorField": [
                                "member_id",
                                "channel_id"
                            ],
                            "stream": "channel_members",
                            "syncMode": "incremental"
                        },
                        "target": "deel/prod/source/slack/data/deel_external/channel_members"
                    },
                    {
                        "resource": {
                            "_meta": {
                                "path": [
                                    "channel_messages"
                                ]
                            },
                            "cursorField": [
                                "float_ts"
                            ],
                            "stream": "channel_messages",
                            "syncMode": "incremental"
                        },
                        "target": "deel/prod/source/slack/data/deel_external/channel_messages"
                    },
                    {
                        "resource": {
                            "_meta": {
                                "path": [
                                    "channels"
                                ]
                            },
                            "cursorField": [
                                "id"
                            ],
                            "stream": "channels",
                            "syncMode": "incremental"
                        },
                        "target": "deel/prod/source/slack/data/deel_external/channels"
                    },
                    {
                        "resource": {
                            "_meta": {
                                "path": [
                                    "threads"
                                ]
                            },
                            "cursorField": [
                                "float_ts"
                            ],
                            "stream": "threads",
                            "syncMode": "incremental"
                        },
                        "target": "deel/prod/source/slack/data/deel_external/threads"
                    },
                    {
                        "resource": {
                            "_meta": {
                                "path": [
                                    "users"
                                ]
                            },
                            "cursorField": [
                                "id"
                            ],
                            "stream": "users",
                            "syncMode": "incremental"
                        },
                        "target": "deel/prod/source/slack/data/deel_external/users"
                    }
                ],
                "expectPubId": None
            }
        }

    def fixture_estuary_cli_zendesk_connector_response(self) -> dict:
        return {
            "deel/prod/source/zendesk/data/deel/source-slack": {
                "autoDiscover": {
                    "addNewBindings": True,
                    "evolveIncompatibleCollections": True
                },
                "endpoint": {
                    "connector": {
                        "image": "ghcr.io/estuary/source-zendesk:v2",
                        "config": {
                            "credentials": {
                                "api_token_sops": "some-api-token",
                                "option_title": "API Token Credentials"
                            },
                            "join_channels": False,
                            "lookback_window": 240,
                            "start_date": "2025-01-01T00:00:00Z",
                            "sops": None
                        }
                    }
                },
                "bindings": [],
                "expectPubId": None
            }
        }

    @patch.object(SlackSDKHook, 'get_user_conversations')
    def test_get_slack_app_channels_without_next_cursor(self, get_user_conversations_mock):

        get_user_conversations_mock.return_value = (
            self.fixture_slack_api_user_conversations_data_without_cursor(), ""
        )

        get_slack_channels_function = getattr(
            self.estuary_management_hook, "_EstuarySlackConnectorManagementHook__get_slack_app_channels"
        )

        available_slack_channel_list = (
            get_slack_channels_function()
        )

        self.assertSetEqual(set(available_slack_channel_list), set(['some-channel-name-2', 'some-channel-name-1']))

    @patch.object(SlackSDKHook, 'get_user_conversations')
    def test_get_slack_app_channels_with_empty_response(self, get_user_conversations_mock):
        get_user_conversations_mock.return_value = (
            self.fixture_slack_api_user_conversations_empty_response(), ""
        )

        get_slack_channels_function = getattr(
            self.estuary_management_hook, "_EstuarySlackConnectorManagementHook__get_slack_app_channels"
        )

        available_slack_channel_list = (
            get_slack_channels_function()
        )

        self.assertListEqual(available_slack_channel_list, [])

    @patch.object(EstuaryFlowHook, 'get_connector_configurations')
    def test_get_estuary_slack_connector_specs_with_valid_connector_config(
        self,
        get_estuary_slack_connector_specs_mock
    ):

        estuary_connector_response = self.fixture_estuary_cli_slack_connector_response()

        get_estuary_slack_connector_specs_mock.return_value = estuary_connector_response

        get_connector_specs_function = getattr(
            self.estuary_management_hook, "_EstuarySlackConnectorManagementHook__get_estuary_slack_connector_specs"
        )

        self.estuary_management_hook.estuary_connector_name = (
            'deel/prod/source/slack/data/deel_external'
        )

        connector_spec = get_connector_specs_function()

        self.assertDictEqual(
            connector_spec, estuary_connector_response['deel/prod/source/slack/data/deel_external/source-slack']
        )

    @patch.object(EstuaryFlowHook, 'get_connector_configurations')
    def test_get_estuary_slack_connector_specs_with_not_valid_connector_config(
        self,
        get_estuary_slack_connector_specs_mock
    ):

        estuary_connector_response = self.fixture_estuary_cli_zendesk_connector_response()

        get_estuary_slack_connector_specs_mock.return_value = estuary_connector_response

        get_connector_specs_function = getattr(
            self.estuary_management_hook, "_EstuarySlackConnectorManagementHook__get_estuary_slack_connector_specs"
        )

        self.estuary_management_hook.estuary_connector_name = 'deel/prod/source/zendesk/data/deel'

        with self.assertRaises(RuntimeError):
            get_connector_specs_function()

    @patch.object(EstuaryFlowHook, 'get_connector_configurations')
    @patch.object(SlackSDKHook, 'get_user_conversations')
    @patch.object(EstuaryFlowHook, 'publish_estuary_connector')
    def test_update_channel_list_no_changes_on_channel_list(
        self,
        publish_estuary_connector_mock,
        get_user_conversations_mock,
        get_connector_configurations_mock
    ):
        slack_hook_response = self.fixture_slack_api_user_conversations_data_without_cursor()
        estuary_connector_response = self.fixture_estuary_cli_slack_connector_response()

        self.estuary_management_hook.estuary_connector_name = 'deel/prod/source/slack/data/deel_external'

        get_user_conversations_mock.return_value = (slack_hook_response, "")
        get_connector_configurations_mock.return_value = estuary_connector_response

        self.estuary_management_hook.update_channel_list()

        self.assertEqual(publish_estuary_connector_mock.call_count, 0)

    @patch.object(EstuaryFlowHook, 'get_connector_configurations')
    @patch.object(SlackSDKHook, 'get_user_conversations')
    @patch.object(EstuaryFlowHook, 'publish_estuary_connector')
    def test_update_channel_list_changing_channels_list(
        self,
        publish_estuary_connector_mock,
        get_user_conversations_mock,
        get_connector_configurations_mock
    ):
        slack_hook_response = self.fixture_slack_api_user_conversations_empty_response()
        estuary_connector_response = self.fixture_estuary_cli_slack_connector_response()

        self.estuary_management_hook.estuary_connector_name = 'deel/prod/source/slack/data/deel_external'

        get_user_conversations_mock.return_value = (slack_hook_response, "")
        get_connector_configurations_mock.return_value = estuary_connector_response

        self.estuary_management_hook.update_channel_list()

        self.assertEqual(publish_estuary_connector_mock.call_count, 1)
