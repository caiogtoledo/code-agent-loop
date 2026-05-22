#!/usr/bin/env bash
set -euo pipefail

readonly SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
readonly SCRIPT_NAME="code-agent-loop.sh"
PASSED=0
FAILED=0
SKIPPED=0

assert_exit_code() {
    local expected="$1"
    local actual="$2"
    local name="$3"
    if [[ "${actual}" -eq "${expected}" ]]; then
        echo "  PASS: ${name}"
        PASSED=$((PASSED + 1))
    else
        echo "  FAIL: ${name} (expected exit ${expected}, got ${actual})"
        FAILED=$((FAILED + 1))
    fi
}

assert_output_contains() {
    local pattern="$1"
    local output="$2"
    local name="$3"
    if echo "${output}" | grep -q -- "${pattern}"; then
        echo "  PASS: ${name}"
        PASSED=$((PASSED + 1))
    else
        echo "  FAIL: ${name} (output does not contain '${pattern}')"
        FAILED=$((FAILED + 1))
    fi
}

assert_file_exists() {
    local path="$1"
    local name="$2"
    if [[ -f "${path}" ]]; then
        echo "  PASS: ${name}"
        PASSED=$((PASSED + 1))
    else
        echo "  FAIL: ${name} (file not found: ${path})"
        FAILED=$((FAILED + 1))
    fi
}

test_usage_no_args() {
    echo "Test: script exits with code 1 when no --prompt provided"
    local exit_code=0
    bash "${SCRIPT_DIR}/${SCRIPT_NAME}" 2>/dev/null || exit_code=$?
    assert_exit_code 1 "${exit_code}" "no args returns exit 1"
}

test_help_flag() {
    echo "Test: --help shows usage"
    local output
    output="$(bash "${SCRIPT_DIR}/${SCRIPT_NAME}" --help 2>&1)" || true
    assert_output_contains "Usage:" "${output}" "--help shows Usage"
    assert_output_contains "--prompt" "${output}" "--help shows --prompt"
}

test_version_flag() {
    echo "Test: --version shows version"
    local output
    output="$(bash "${SCRIPT_DIR}/${SCRIPT_NAME}" --version 2>&1)" || true
    assert_output_contains "version" "${output}" "--version shows version"
}

test_prompt_required() {
    echo "Test: --prompt is validated as required"
    local exit_code=0
    bash "${SCRIPT_DIR}/${SCRIPT_NAME}" -d /tmp 2>/dev/null || exit_code=$?
    assert_exit_code 1 "${exit_code}" "missing --prompt returns exit 1"
}

test_unknown_flag() {
    echo "Test: unknown flag causes error"
    local exit_code=0
    bash "${SCRIPT_DIR}/${SCRIPT_NAME}" --invalid-flag 2>/dev/null || exit_code=$?
    assert_exit_code 1 "${exit_code}" "unknown flag returns exit 1"
}

test_install() {
    echo "Test: --install creates script in ~/.local/bin"
    local tmp_home
    tmp_home="$(mktemp -d)"
    local exit_code=0
    HOME="${tmp_home}" bash "${SCRIPT_DIR}/${SCRIPT_NAME}" --install 2>/dev/null || exit_code=$?
    assert_exit_code 0 "${exit_code}" "install exits 0"
    assert_file_exists "${tmp_home}/.local/bin/${SCRIPT_NAME}" "script installed"
    rm -rf "${tmp_home}"
}

test_install_uninstall_cycle() {
    echo "Test: install then uninstall cycle"
    local tmp_home
    tmp_home="$(mktemp -d)"
    HOME="${tmp_home}" bash "${SCRIPT_DIR}/${SCRIPT_NAME}" --install 2>/dev/null
    local exit_code=0
    HOME="${tmp_home}" bash "${SCRIPT_DIR}/${SCRIPT_NAME}" --uninstall 2>/dev/null || exit_code=$?
    assert_exit_code 0 "${exit_code}" "uninstall exits 0"
    if [[ -f "${tmp_home}/.local/bin/${SCRIPT_NAME}" ]]; then
        echo "  FAIL: script still exists after uninstall"
        FAILED=$((FAILED + 1))
    else
        echo "  PASS: script removed after uninstall"
        PASSED=$((PASSED + 1))
    fi
    rm -rf "${tmp_home}"
}

test_chain_plan_missing() {
    echo "Test: --chain with missing file causes error"
    local exit_code=0
    bash "${SCRIPT_DIR}/${SCRIPT_NAME}" --chain /nonexistent/file.md 2>/dev/null || exit_code=$?
    assert_exit_code 1 "${exit_code}" "missing chain plan returns exit 1"
}

test_file_flag_missing() {
  echo "Test: -f with missing file causes error"
  local exit_code=0
  bash "${SCRIPT_DIR}/${SCRIPT_NAME}" -p "test" -f /nonexistent/file.txt 2>/dev/null || exit_code=$?
  assert_exit_code 1 "${exit_code}" "missing -f file returns exit 1"
}

test_max_iterations_validation() {
  echo "Test: --max-iterations with non-numeric value causes error"
  local exit_code=0
  bash "${SCRIPT_DIR}/${SCRIPT_NAME}" -p "test" --max-iterations abc 2>/dev/null || exit_code=$?
  assert_exit_code 1 "${exit_code}" "non-numeric max-iterations returns exit 1"
}

test_port_validation() {
  echo "Test: --port with non-numeric value causes error"
  local exit_code=0
  bash "${SCRIPT_DIR}/${SCRIPT_NAME}" -p "test" --serve --port abc 2>/dev/null || exit_code=$?
  assert_exit_code 1 "${exit_code}" "non-numeric port returns exit 1"
}

test_serve_default_port() {
  echo "Test: --serve help text mentions port 4096"
  local output
  output="$(bash "${SCRIPT_DIR}/${SCRIPT_NAME}" --help 2>&1)" || true
  assert_output_contains "4096" "${output}" "help shows default port 4096"
}

echo "=========================================="
echo "  code-agent-loop.sh Test Suite"
echo "=========================================="
echo ""

test_usage_no_args
test_help_flag
test_version_flag
test_prompt_required
test_unknown_flag
test_install
test_install_uninstall_cycle
test_chain_plan_missing
test_file_flag_missing
test_max_iterations_validation
test_port_validation
test_serve_default_port

echo ""
echo "=========================================="
echo "  Results: ${PASSED} passed, ${FAILED} failed"
echo "=========================================="

[[ ${FAILED} -eq 0 ]] && exit 0 || exit 1
