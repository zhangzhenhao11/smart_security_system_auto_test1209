*** Settings ***
Documentation     报警记录 + 待处理报警
Resource          ../common_port/variables.resource

*** Keywords ***
后台校验报警记录与录音
    [Arguments]    ${alert_id}    ${device_id}
    ${headers}=    Create Dictionary    Authorization=Bearer ${backend_token}    Content-Type=application/json
    &{params}=    Create Dictionary    gatewayId=${device_id}    pageNum=1    pageSize=100
    ${max_wait}    Set Variable    120s
    ${poll_interval}    Set Variable    5s
    Log    开始轮询等待audioFile生成，最长等待：${max_wait}，间隔${poll_interval}
    ${audio_file}=    Wait Until Keyword Succeeds    ${max_wait}    ${poll_interval}    单次查询告警并校验audioFile    ${alert_id}    ${device_id}    ${headers}
    Log    ✅ 录音文件地址正常，audioFile=${audio_file}
    Return From Keyword    ${record_info}
    # 子关键字：单次查询（每次执行=刷新一次接口）

单次查询告警并校验audioFile
    [Arguments]    ${alert_id}    ${device_id}    ${headers}
    &{params}=    Create Dictionary    gatewayId=${device_id}    pageNum=1    pageSize=100
    ${resp}=    GET On Session    backend    /safety/bully/selectBullyRecordList    params=${params}    headers=${headers}    expected_status=any
    ${status_code}=    Set Variable    ${resp.status_code}
    Run Keyword If    ${status_code} != 200    Fail    查询报警记录接口请求失败，状态码:${status_code}
    ${resp_json}=    Set Variable    ${resp.json()}
    Log    报警记录接口完整返回JSON：${resp_json}
    ${bully_record_list}=    Get From Dictionary    ${resp_json}    rows
    ${record_found}=    Set Variable    ${False}
    ${record_info}=    Set Variable    ${None}
    FOR    ${row}    IN    @{bully_record_list}
        ${row_terminal_alarm_id}=    Get From Dictionary    ${row}    alarmId
        ${row_device_id}=    Get From Dictionary    ${row}    deviceId
        ${row_alarm_type}=    Get From Dictionary    ${row}    alarmType
        # 安全读取status，key不存在不会报错
        ${row_status}=    Run Keyword And Return Status    Get From Dictionary    ${row}    status
        ${is_match}=    Evaluate    '${row_terminal_alarm_id}' == '${alert_id}'
        ${record_found}=    Set Variable If    ${is_match}    ${True}    ${record_found}
        ${record_info}=    Set Variable If    ${is_match}    ${row}    ${record_info}
        Run Keyword If    ${is_match}    Exit For Loop
    END
    Run Keyword If    not ${record_found}    Fail    报警记录校验失败：未找到alarmId=${alert_id}的报警记录
    Log    ✅ 找到对应报警记录，记录详情：${record_info}
    # 【修复】用Get From Dictionary，去掉Evaluate，规避url语法报错
    ${audio_file}=    Get From Dictionary    ${record_info}    audioFile    default=None
    Run Keyword If    '${audio_file}' == 'None'    Fail    ❌ 当前刷新查询audioFile仍然为空，继续等待录音上传
    Set Suite Variable    ${record_info}    ${record_info}
    Return From Keyword    ${audio_file}

查询待处理报警并获取pending_id
    [Arguments]    ${alert_id}    ${device_id}
    [Documentation]    根据alarmId+deviceId，在selectPendingRecords列表中找到待处理记录主键id（删除用）
    ${headers}=    Create Dictionary    Authorization=Bearer ${backend_token}    Content-Type=application/json
    &{params}=    Create Dictionary    pageNum=1    pageSize=100
    ${resp}=    GET On Session    api_session    /safety/bully/selectPendingRecords    params=${params}    headers=${headers}    expected_status=any
    Run Keyword If    ${resp.status_code} != 200    Fail    查询待处理报警接口失败
    ${resp_json}=    Call Method    ${resp}    json
    ${list_data}=    Get From Dictionary    ${resp_json}    data
    ${pending_id}=    Set Variable    ${None}
    FOR    ${row}    IN    @{list_data}
        ${row_alarmId}=    Get From Dictionary    ${row}    alarmId
        ${row_devId}=    Get From Dictionary    ${row}    deviceId
        ${is_match}=    Evaluate    '${row_alarmId}' == '${alert_id}' and '${row_devId}' == '${device_id}'
        ${pending_id}=    Set Variable If    ${is_match}    ${row["id"]}    ${pending_id}
        Run Keyword If    ${is_match}    Exit For Loop
    END
    Run Keyword If    ${pending_id} == ${None}    Fail    待处理列表未找到alarmId=${alert_id}记录，无法删除
    Log    ✅ 待处理记录主键id=${pending_id}
    Return From Keyword    ${pending_id}

删除待处理报警
    [Arguments]    ${pending_id}
    [Documentation]    删除待处理报警，入参是selectPendingRecords返回的数字主键id
    ${headers}=    Create Dictionary    Authorization=Bearer ${backend_token}    Content-Type=application/json
    ${params}=    Create Dictionary    id=${pending_id}
    ${resp}=    DELETE On Session    backend    /safety/bully/deletePendingRecord    params=${params}    headers=${headers}    expected_status=any
    Log    删除响应码：${resp.status_code}，返回内容：${resp.text}
    Run Keyword If    ${resp.status_code} != 200    Fail    删除待处理报警失败，pending_id=${pending_id}
