*** Settings ***
Documentation     设备管理-设备在线状态、-设备报警手机号和音量
Resource          ../common_port/variables.resource

*** Keywords ***
校验设备在线状态
    [Arguments]    ${target_device_id}
    ${headers}=    Create Dictionary    Authorization=Bearer ${backend_token}    Content-Type=application/json
    ${resp}=    POST On Session    backend    url=/safety/bully/seleteAllBullys?pageNum=1&pageSize=100    headers=${headers}    json=${EMPTY}    expected_status=any
    Log    设备列表接口返回：${resp.text}
    ${resp_json}=    Set Variable    ${resp.json()}
    ${device_list}=    Get From Dictionary    ${resp_json}    rows
    ${found}=    Set Variable    ${False}
    ${online}=    Set Variable    ${False}
    FOR    ${device_item}    IN    @{device_list}
        ${dev_id}=    Get From Dictionary    ${device_item}    deviceId
        ${dev_id_str}=    Convert To String    ${dev_id}
        ${target_id_str}=    Convert To String    ${target_device_id}
        ${is_same}=    Run Keyword And Return Status    Should Be Equal As Strings    ${dev_id_str}    ${target_id_str}
        ${found}    Run Keyword If    ${is_same}    Set Variable    ${True}
        ${tmp_online}=    Run Keyword If    ${is_same}    Get From Dictionary    ${device_item}    online
        ${online}    Run Keyword If    ${is_same}    Set Variable    ${tmp_online}
        Run Keyword If    ${is_same}    Exit For Loop
    END
    IF    ${found} == ${False}
        Fail    错误：在设备列表中未找到设备ID【${target_device_id}】
    END
    Log    【${target_device_id}】设备在线状态：${online}
    Should Be Equal    ${online}    ${1}    msg=设备离线，终止测试

修改设备报警手机号和音量-old
    [Arguments]    ${dev_id}    ${alert_phone}    ${set_volume}
    ${headers}=    Create Dictionary    Authorization=Bearer ${backend_token}    Content-Type=application/json
    ${body}=    Create Dictionary    deviceId=${dev_id}    alertPhone=${alert_phone}    volume=${set_volume}
    ${resp}=    POST On Session    backend    /safety/bully/tcpSetConfig    json=${body}    headers=${headers}
    Should Be Equal As Integers    ${resp.status_code}    200    msg=修改设备参数失败
    Log    修改设备配置成功，deviceId:${dev_id}, alertPhone:${alert_phone}, volume:${set_volume}

修改设备报警手机号和音量
    [Arguments]    ${dev_id}    ${callPhoneOne}    ${callPhoneTwo}    ${callPhoneThree}    ${set_volume}
    Should Not Be Empty    ${dev_id}    msg=传入的dev_id为空！
    Log    传入dev_id：${dev_id}    console=TRUE
    ${resp_json}=    Evaluate    __import__("requests").post("https://safety.zcwuli.com/safety/bully/tcpSetConfig?deviceId=${dev_id}&volume=${set_volume}&callPhoneOne=${callPhoneOne}&callPhoneTwo=${callPhoneTwo}&callPhoneThree=${callPhoneThree}", headers={"Authorization":"Bearer ${backend_token}"})
    Log    tcpSetConfig接口完整返回：${resp_json.json()}    console=TRUE
    ${code}=    Get From Dictionary    ${resp_json.json()}    code
    ${msg}=    Get From Dictionary    ${resp_json.json()}    msg
    Should Be Equal As Integers    ${code}    200    msg=修改设备参数业务失败, 返回：${resp_json.json()}
    Log    ✅ 修改设备配置接口调用完成, deviceId:${dev_id}
