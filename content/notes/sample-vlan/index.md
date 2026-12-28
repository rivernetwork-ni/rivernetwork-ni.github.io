---
title: "[예시] 스위치 VLAN 분리와 트렁크 설정"
date: 2026-12-28T09:00:00+09:00
draft: false
summary: "글 형식을 보여 주는 예시입니다. 실제 글을 올린 뒤 이 폴더를 삭제하세요."
years: ["2026"]
vendors: ["Cisco"]
tags: ["VLAN", "스위치"]
---

> 글 형식을 보여 주는 예시입니다. 실제 구축 사례가 아니며, 주소와 이름은 모두 지어낸 값입니다.

## 무엇을 하는 설정인가

사무용 단말과 생산 설비를 다른 VLAN으로 나누고, 두 스위치 사이를 트렁크로 연결합니다.

```mermaid
flowchart TD
  CORE[코어 스위치] -- "트렁크: VLAN 10, 20" --> ACC[액세스 스위치]
  ACC -- VLAN 10 --> PC[사무용 PC]
  ACC -- VLAN 20 --> PLC[생산 설비]
```

## 환경

| 항목 | 내용 |
|---|---|
| 장비 | Cisco Catalyst (IOS / IOS-XE) |
| VLAN 10 | 사무망, 192.168.10.0/24 |
| VLAN 20 | 생산망, 192.168.20.0/24 |

## 설정

```text
vlan 10
 name OFFICE
vlan 20
 name FACTORY
!
interface GigabitEthernet1/0/1
 description PC
 switchport mode access
 switchport access vlan 10
 spanning-tree portfast
!
interface GigabitEthernet1/0/24
 description TO-CORE
 switchport mode trunk
 switchport trunk allowed vlan 10,20
```

`allowed vlan`으로 필요한 VLAN만 통과시키면 불필요한 브로드캐스트가 넘어가지 않습니다.

## 동작 확인

```text
show vlan brief
show interfaces trunk
```

## 주의할 점

운영 중인 트렁크에 VLAN을 추가할 때는 `switchport trunk allowed vlan add 30`처럼 **`add`를 붙여야 합니다.** 빠뜨리면 기존 허용 목록이 통째로 바뀌어 통신이 끊깁니다.
