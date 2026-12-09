*** Settings ***
Documentation     系统管理模块-总入口，统一导入所有子关键字
Library           RequestsLibrary
Library           Collections
Library           BuiltIn
Library           String
Variables         ../config.yaml

*** Variables ***
${GLOBAL_WAIT}    3s
${AUDIO_WAIT}     8s
${API_HOST}       https://safety.zcwuli.com
