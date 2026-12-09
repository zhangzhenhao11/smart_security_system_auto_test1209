*** Settings ***

*** Variables ***
${FFPLAY_PATH}    D:/zdhsoftware/ffmpeg-9.0.2-full_build/bin/ffplay.exe

*** Keywords ***
异步播放音频
    [Arguments]    ${audio_file}    ${volume}=100
    [Documentation]    异步启动ffplay播放音频，立刻返回，不阻塞。返回进程pid（不再返回Popen对象）
    ${pid}=    Evaluate    subprocess.Popen([r"${FFPLAY_PATH}", "-autoexit", "-nodisp", "-volume", "${volume}", r"${audio_file}"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL).pid    subprocess
    [Return]    ${pid}

同步播放音频
    [Arguments]    ${audio_file}    ${volume}=100
    [Documentation]    启动播放并原地wait，阻塞直到播放结束
    ${rc}=    Evaluate    subprocess.Popen([r"${FFPLAY_PATH}", "-autoexit", "-nodisp", "-volume", "${volume}", r"${audio_file}"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL).wait()    subprocess
    [Return]    ${rc}

停止音频 By Pid
    [Arguments]    ${pid}
    [Documentation]    根据pid杀掉ffplay进程（Windows）
    Run Process    taskkill /F /PID ${pid}

播放唤醒音频
    [Arguments]    ${audio_file}
    Evaluate    __import__("subprocess").Popen([r"D:/zdhsoftware/ffmpeg-9.0.2-full_build/bin/ffplay.exe", "-autoexit", "-nodisp", r"${audio_file}"])
    Sleep    ${AUDIO_WAIT}
