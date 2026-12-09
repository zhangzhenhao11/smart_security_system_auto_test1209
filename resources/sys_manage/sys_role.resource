*** Settings ***
Documentation     通话列表(正川)
Resource          variables.resource

*** Keywords ***
获取终端告警ID
    [Arguments]    ${token}
    ${headers}=    Create Dictionary    Authorization    Bearer ${token}
    ${resp}=    GET On Session    api_session    /device/list    headers=${headers}
    ${resp_json}=    Call Method    ${resp}    json
    ${device_id}=    Get From Dictionary    ${resp_json}[data][0]    id
    Return    ${device_id}
