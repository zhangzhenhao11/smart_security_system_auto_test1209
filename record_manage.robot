*** Settings ***
Documentation     记录管理用例-门禁记录、车辆识别记录、一键报警记录、电子围墙记录
Suite Setup       Create Session    api_session    ${API_HOST}    verify=False
Suite Teardown    Delete All Sessions
Resource          resources/variables.resource
Resource          resources/base_api_keywords.resource
Resource          resources/adb_audio_keywords.resource
Resource          resources/anti_bully_keywords.resource
Resource          resources/assert_lib.resource
Resource          resources/device_manage_keywords.resource
Resource          resources/assert_lib.resource
Resource          resources/sys_manage_keywords.resource
Resource          resources/record_manage_keywords.resource

*** Test Cases ***
TC001_无线防欺凌设备唤醒报警全流程
    [Documentation]    全流程：设备在线校验-修改报警手机号与音量-播放唤醒音频-等待手机来电-接听-挂断-后台校验报警记录与录音
    [Setup]    登录后台管理系统    ${admin_user}    ${admin_pwd}
    Comment    校验设备在线状态    ${device_id}
    Comment    修改设备报警手机号和音量    ${device_id} \ \ \ \ \ \    ${alert_phone}    ${set_volume}
    Comment    播放唤醒音频    ${audio_path}
    Comment    Wait Until Keyword Succeeds    ${GLOBAL_WAIT}    2s    判断手机来电
    Comment    判断手机来电
    Comment    接听来电
    Comment    检查通话状态为通话中
    Comment    挂断通话
    Comment    检查通话空闲状态
    Comment    ${device_id}=    获取终端告警ID    ${token}
    Comment    后台校验报警记录与录音    ${token}    ${device_id}
    [Teardown]    环境清理
