"""Run: python3 -m unittest discover -s mcp"""
import io
import json
import os
import sys
import unittest
from unittest import mock

sys.path.insert(0, os.path.dirname(__file__))
import rocketchat_mcp as server  # noqa: E402

ROOMS = [
    {"rid": "dm1", "t": "d", "name": "mallory", "fname": "developers"},
    {"rid": "g1", "t": "p", "name": "developers"},
]


def call(name, **arguments):
    return server.handle("tools/call", {"name": name, "arguments": arguments})


class ServerTest(unittest.TestCase):
    def setUp(self):
        patcher = mock.patch.object(server, "rooms", lambda: ROOMS)
        patcher.start()
        self.addCleanup(patcher.stop)

    def test_display_name_cannot_impersonate_a_channel(self):
        for name in ("#developers", "developers"):
            self.assertEqual(server.room(name)["rid"], "g1")
        self.assertEqual(server.room("@mallory")["rid"], "dm1")
        with self.assertRaises(server.ToolError):
            server.room("@developers")

    def test_sending_is_off_by_default(self):
        with mock.patch.dict(os.environ, {}, clear=True):
            self.assertTrue(call("send_message", channel="#developers", text="x")["isError"])

    def test_bad_token_is_never_echoed(self):
        env = {"RC_URL": "https://x.invalid", "RC_USER_ID": "u", "RC_TOKEN": "SEC\nRET"}
        with mock.patch.dict(os.environ, env):
            result = call("read_messages", channel="#developers")
        self.assertNotIn("SEC", json.dumps(result))

    def test_system_messages_are_hidden(self):
        self.assertEqual(server.brief([{"t": "uj", "msg": "someone"}]), [])

    def test_bad_input_does_not_stop_the_server(self):
        lines = io.StringIO('5\n[1]\n{"id":1,"method":"ping","params":[1]}\n')
        lines.reconfigure = lambda **kw: None
        out = io.StringIO()
        out.reconfigure = lambda **kw: None
        with mock.patch.object(sys, "stdin", lines), mock.patch.object(sys, "stdout", out):
            server.main()
        self.assertEqual(json.loads(out.getvalue())["id"], 1)


if __name__ == "__main__":
    unittest.main()
