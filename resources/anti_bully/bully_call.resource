*** Settings ***
Documentation     通话列表(正川)
Resource          ../common_port/variables.resource

*** Keywords ***
获取终端告警ID
    [Arguments]    ${device_id}    ${answer_time}
    ${headers}=    Create Dictionary    Authorization=Bearer ${backend_token}    Content-Type=application/json
    &{params}=    Create Dictionary    gatewayId=${device_id}    pageNum=1    pageSize=100
    ${resp}=    GET On Session    backend    /safety/bully/selectTerminalCallList    params=${params}    headers=${headers}    expected_status=any
    ${status_code}=    Set Variable    ${resp.status_code}
    Run Keyword If    ${status_code} != 200    Fail    查询通话列表接口请求失败，状态码:${status_code}
    ${resp_json}=    Set Variable    ${resp.json()}
    Log    接口完整返回JSON：${resp_json}
    ${data_list}=    Get From Dictionary    ${resp_json}    rows
    ${alert_id}=    Set Variable    ${None}
    FOR    ${row}    IN    @{data_list}
        ${row_device_id}=    Get From Dictionary    ${row}    deviceId
        ${row_answer_time}=    Get From Dictionary    ${row}    answerTime
        ${row_terminal_alarm_id}=    Get From Dictionary    ${row}    terminalAlarmId
        # answerTime为空直接跳过
        ${time_is_none}=    Run Keyword And Return Status    Should Be Equal    ${row_answer_time}    ${None}
        Run Keyword If    ${time_is_none}    Continue For Loop
        ${row_answer_time_19}=    String.Get Substring    ${row_answer_time}    0    19
        ${row_answer_time_fmt}=    String.Replace String    ${row_answer_time_19}    T    ${SPACE}
        ${id_ok}=    Run Keyword And Return Status    Should Be Equal    ${row_device_id}    ${device_id}
        ${time_ok}=    Run Keyword And Return Status    Should Be Equal    ${row_answer_time_fmt}    ${answer_time}
        ${is_match}=    Evaluate    ${id_ok} and ${time_ok}
        # 核心修复：Set Variable If
        ${alert_id}=    Set Variable If    ${is_match}    ${row_terminal_alarm_id}    ${alert_id}
        Run Keyword If    ${is_match}    Exit For Loop
    END
    Run Keyword If    ${alert_id} == ${None}    Fail    未找到匹配记录：deviceId=${device_id}，answerTime=${answer_time}
    Log    匹配成功，终端告警ID: ${alert_id}
    Return From Keyword    ${alert_id}

获取终端告警IDNEW
    [Arguments]    ${device_id}    ${answer_time}
    [Documentation]    传入的 ${answer_time} 格式示例：2026-11-06 10:01:10
    ...    接口返回的 answerTime 截取后转成同格式时间戳
    ...    两个时间戳差值绝对值 ≤10 即判定时间匹配，需要调宽 / 调窄窗口，直接修改 ${window}= Set Variable 60 的数字即可
    ...    输入时间默认东八区，兼容带毫秒、不带毫秒两种时间字符串，直接生成本地时间戳，不做UTC转换
    ${headers}=    Create Dictionary    Authorization=Bearer ${backend_token}    Content-Type=application/json
    &{params}=    Create Dictionary    gatewayId=${device_id}    pageNum=1    pageSize=100
    ${resp}=    GET On Session    backend    /safety/bully/selectTerminalCallList    params=${params}    headers=${headers}    expected_status=any
    ${status_code}=    Set Variable    ${resp.status_code}
    Run Keyword If    ${status_code} != 200    Fail    查询通话列表接口请求失败，状态码:${status_code}
    ${resp_json}=    Set Variable    ${resp.json()}
    Log    接口完整返回JSON：${resp_json}    console=True
    ${data_list}=    Get From Dictionary    ${resp_json}    rows
    ${alert_id}=    Set Variable    ${None}
    ${window}=    Set Variable    10
    ${ref_ts}=    Evaluate    (__import__('datetime').datetime.strptime("${answer_time}","%Y-%m-%d %H:%M:%S.%f") if "." in "${answer_time}" else __import__('datetime').datetime.strptime("${answer_time}","%Y-%m-%d %H:%M:%S")).timestamp()
    Log    参考时间【${answer_time}】对应时间戳：${ref_ts}，匹配窗口 ±${window}s    console=True
    FOR    ${row}    IN    @{data_list}
        ${row_device_id}=    Get From Dictionary    ${row}    deviceId
        ${row_answer_time}=    Get From Dictionary    ${row}    answerTime
        ${row_terminal_alarm_id}=    Get From Dictionary    ${row}    terminalAlarmId
        ${time_is_none}=    Run Keyword And Return Status    Should Be Equal    ${row_answer_time}    ${None}
        Run Keyword If    ${time_is_none}    Continue For Loop
        ${len_time}=    Get Length    ${row_answer_time}
        ${len_ok}=    Evaluate    ${len_time} >= 19
        Run Keyword If    ${len_ok} == False    Continue For Loop
        ${row_answer_time_19}=    Get Substring    ${row_answer_time}    0    19
        ${row_answer_time_fmt}=    Replace String    ${row_answer_time_19}    T    ${SPACE}
        Log    本条原始answerTime：${row_answer_time} → 格式化后：${row_answer_time_fmt}    console=True
        ${dev_id_str}=    Convert To String    ${device_id}
        ${row_dev_str}=    Convert To String    ${row_device_id}
        ${id_ok}=    Run Keyword And Return Status    Should Be Equal    ${row_dev_str}    ${dev_id_str}
        Run Keyword If    ${id_ok} == False    Continue For Loop
        ${row_ts}=    Evaluate    (__import__('datetime').datetime.strptime("${row_answer_time_fmt}","%Y-%m-%d %H:%M:%S.%f") if "." in "${row_answer_time_fmt}" else __import__('datetime').datetime.strptime("${row_answer_time_fmt}","%Y-%m-%d %H:%M:%S")).timestamp()
        ${diff}=    Evaluate    abs(${row_ts} - ${ref_ts})
        ${time_ok}=    Evaluate    ${diff} <= ${window}
        Log    本条时间戳：${row_ts}，差值：${diff}s，时间匹配：${time_ok}    console=True
        ${alert_id}=    Set Variable If    ${time_ok}    ${row_terminal_alarm_id}    ${alert_id}
        Run Keyword If    ${time_ok}    Exit For Loop
    END
    Run Keyword If    ${alert_id} == ${None}    Fail    未找到匹配记录：deviceId=${device_id}，参考时间${answer_time}，时间窗口±${window}s
    Log    ✅ 匹配成功，终端告警ID: ${alert_id}    console=True
    Return From Keyword    ${alert_id}
