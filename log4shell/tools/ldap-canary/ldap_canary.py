#!/usr/bin/env python3
"""A harmless LDAP listener that records JNDI lookup attempts and returns no objects."""

from __future__ import annotations

import json
import os
import socketserver
from datetime import datetime, timezone

EVENT_FILE = "/events/ldap-callbacks.jsonl"


def read_exact(sock, size: int) -> bytes:
    chunks = bytearray()
    while len(chunks) < size:
        part = sock.recv(size - len(chunks))
        if not part:
            raise ConnectionError("peer closed the LDAP connection")
        chunks.extend(part)
    return bytes(chunks)


def read_ber_message(sock) -> bytes:
    first = read_exact(sock, 2)
    if first[0] != 0x30:
        raise ValueError("expected LDAPMessage BER sequence")
    length_byte = first[1]
    if length_byte < 0x80:
        content_length = length_byte
        header = first
    else:
        length_octets = length_byte & 0x7F
        if length_octets == 0 or length_octets > 4:
            raise ValueError("unsupported BER length")
        encoded_length = read_exact(sock, length_octets)
        content_length = int.from_bytes(encoded_length, "big")
        header = first + encoded_length
    return header + read_exact(sock, content_length)


def parse_message(message: bytes) -> tuple[int, int]:
    offset = 2
    if message[1] & 0x80:
        offset += message[1] & 0x7F
    if message[offset] != 0x02:
        raise ValueError("missing LDAP message ID")
    id_len = message[offset + 1]
    message_id = int.from_bytes(message[offset + 2 : offset + 2 + id_len], "big", signed=True)
    operation_offset = offset + 2 + id_len
    operation_tag = message[operation_offset]
    return message_id, operation_tag


def encode_length(length: int) -> bytes:
    if length < 0x80:
        return bytes([length])
    encoded = length.to_bytes((length.bit_length() + 7) // 8, "big")
    return bytes([0x80 | len(encoded)]) + encoded


def tlv(tag: int, value: bytes) -> bytes:
    return bytes([tag]) + encode_length(len(value)) + value


def ldap_result(message_id: int, response_tag: int) -> bytes:
    message_id_bytes = message_id.to_bytes(max(1, (message_id.bit_length() + 8) // 8), "big", signed=True)
    protocol_op = tlv(response_tag, b"\x0a\x01\x00" + tlv(0x04, b"") + tlv(0x04, b""))
    return tlv(0x30, tlv(0x02, message_id_bytes) + protocol_op)


def record_callback(peer: str, message_id: int, operation: str) -> None:
    os.makedirs(os.path.dirname(EVENT_FILE), exist_ok=True)
    event = {
        "timestamp": datetime.now(timezone.utc).isoformat(),
        "peer": peer,
        "message_id": message_id,
        "operation": operation,
        "evidence": "LDAP request received; no LDAP entry or remote class was returned",
    }
    with open(EVENT_FILE, "a", encoding="utf-8") as handle:
        handle.write(json.dumps(event, sort_keys=True) + "\n")
        handle.flush()
    os.chmod(EVENT_FILE, 0o666)
    print("JNDI_CALLBACK " + json.dumps(event, sort_keys=True), flush=True)


class LDAPHandler(socketserver.BaseRequestHandler):
    def handle(self) -> None:
        peer = f"{self.client_address[0]}:{self.client_address[1]}"
        self.request.settimeout(4.0)
        try:
            while True:
                message = read_ber_message(self.request)
                message_id, operation_tag = parse_message(message)
                if operation_tag == 0x60:
                    operation = "bind"
                    response_tag = 0x61
                elif operation_tag == 0x63:
                    operation = "search"
                    response_tag = 0x65
                    record_callback(peer, message_id, operation)
                else:
                    operation = f"ldap-op-0x{operation_tag:02x}"
                    response_tag = 0x65
                    record_callback(peer, message_id, operation)
                self.request.sendall(ldap_result(message_id, response_tag))
        except (ConnectionError, OSError, TimeoutError):
            return
        except Exception as error:  # Keep a malformed probe from crashing the listener.
            print(f"LDAP_CANARY_ERROR peer={peer} error={error}", flush=True)


class ThreadingLDAPServer(socketserver.ThreadingTCPServer):
    allow_reuse_address = True
    daemon_threads = True


if __name__ == "__main__":
    with ThreadingLDAPServer(("0.0.0.0", 1389), LDAPHandler) as server:
        print("LDAP canary listening on 0.0.0.0:1389", flush=True)
        server.serve_forever()
