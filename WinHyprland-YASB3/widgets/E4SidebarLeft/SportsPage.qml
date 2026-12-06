// end4 FootballPage 의 YASB 이식본: 축구 경기 결과·일정·실시간 점수와 순위 (ESPN 공개 데이터). GPL-3.0
// 원본의 승부 예측 계산은 빼고 경기 / 순위 를 보여 준다. 진행 중인 경기가 있으면 1분마다 새로 받는다.
import QtQuick
import QtQuick.Controls
import "../../end4"

Item {
    id: root
    property bool active: false
    readonly property var leagues: [
        { id: "eng.1", n: "프리미어리그" }, { id: "esp.1", n: "라리가" }, { id: "ita.1", n: "세리에 A" },
        { id: "ger.1", n: "분데스리가" }, { id: "fra.1", n: "리그 1" }, { id: "uefa.champions", n: "챔피언스리그" },
        { id: "uefa.europa", n: "유로파리그" }, { id: "kor.1", n: "K리그1" }, { id: "jpn.1", n: "J1리그" },
        { id: "por.1", n: "포르투갈" }, { id: "ned.1", n: "에레디비시" }, { id: "usa.1", n: "MLS" }
    ]
    readonly property string league: Config.store.sportsLeague
    property string tab: "matches"     // matches | table
    property int dayShift: 0
    property var matches: []
    property var table: []
    property string status: ""
    property int reqId: 0
    readonly property bool anyLive: matches.some(m => m.state === "in")

    function ymd(d) { return d.getFullYear() + ("0" + (d.getMonth() + 1)).slice(-2) + ("0" + d.getDate()).slice(-2) }
    readonly property date day: { const d = new Date(); d.setDate(d.getDate() + dayShift); return d }

    function get(url, done) {
        const x = new XMLHttpRequest()
        x.onreadystatechange = () => {
            if (x.readyState !== XMLHttpRequest.DONE) return
            let d = null
            try { d = JSON.parse(x.responseText) } catch (e) { d = null }
            done(x.status, d)
        }
        x.open("GET", url)
        x.send()
    }
    function load() {
        if (!active) return
        const id = ++reqId
        status = "불러오는 중..."
        if (tab === "matches") {
            get("https://site.api.espn.com/apis/site/v2/sports/soccer/" + league + "/scoreboard?dates=" + ymd(day), (st, d) => {
                if (id !== reqId) return
                if (st !== 200 || !d) { status = st === 0 ? "연결하지 못했어요" : "데이터를 못 받았어요 (" + st + ")"; matches = []; return }
                const out = []
                for (const e of (d.events || [])) {
                    const c = (e.competitions || [])[0] || {}
                    const cs = c.competitors || []
                    const home = cs.find(x => x.homeAway === "home") || cs[0] || {}
                    const away = cs.find(x => x.homeAway === "away") || cs[1] || {}
                    const t = (e.status || {}).type || {}
                    out.push({
                        state: t.state || "pre",
                        detail: t.shortDetail || "",
                        time: e.date ? Qt.formatTime(new Date(e.date), "HH:mm") : "",
                        homeName: (home.team || {}).shortDisplayName || (home.team || {}).displayName || "",
                        homeLogo: (home.team || {}).logo || "",
                        homeScore: home.score !== undefined ? String(home.score) : "",
                        homeWin: !!home.winner,
                        awayName: (away.team || {}).shortDisplayName || (away.team || {}).displayName || "",
                        awayLogo: (away.team || {}).logo || "",
                        awayScore: away.score !== undefined ? String(away.score) : "",
                        awayWin: !!away.winner,
                        venue: ((c.venue || {}).fullName) || ""
                    })
                }
                matches = out
                status = out.length === 0 ? "이 날은 경기가 없어요" : ""
            })
        } else {
            get("https://site.api.espn.com/apis/v2/sports/soccer/" + league + "/standings", (st, d) => {
                if (id !== reqId) return
                if (st !== 200 || !d) { status = st === 0 ? "연결하지 못했어요" : "데이터를 못 받았어요 (" + st + ")"; table = []; return }
                const groups = d.children && d.children.length ? d.children : [d]
                const out = []
                for (const g of groups) {
                    const entries = ((g.standings || {}).entries) || []
                    if (groups.length > 1) out.push({ header: g.name || g.abbreviation || "" })
                    const rows = entries.map(en => {
                        const stat = {}
                        for (const s of (en.stats || [])) stat[s.name] = s.displayValue !== undefined ? s.displayValue : s.value
                        return {
                            rank: parseInt(stat.rank) || 0, name: (en.team || {}).shortDisplayName || (en.team || {}).displayName || "",
                            logo: (((en.team || {}).logos || [])[0] || {}).href || "",
                            p: stat.gamesPlayed || "", w: stat.wins || "", dr: stat.ties || "", l: stat.losses || "",
                            gd: stat.pointDifferential || "", pts: stat.points || ""
                        }
                    }).sort((a, b) => a.rank - b.rank)
                    for (const r of rows) out.push(r)
                }
                table = out
                status = out.length === 0 ? "순위표가 없어요 (토너먼트 기간일 수 있어요)" : ""
            })
        }
    }
    onActiveChanged: if (active) load()
    onLeagueChanged: load()
    onTabChanged: load()
    onDayShiftChanged: load()
    Timer { interval: 60000; repeat: true; running: root.active && root.tab === "matches" && root.anyLive; onTriggered: root.load() }

    // ------------------------------------------------ 리그
    Flow {
        id: leagueFlow
        width: parent.width
        spacing: 6
        Repeater {
            model: root.leagues
            delegate: RippleButton {
                id: lg
                required property var modelData
                implicitHeight: 30; implicitWidth: lgText.implicitWidth + 22; buttonRadius: 15
                toggled: root.league === modelData.id
                colBackground: Appearance.colors.colLayer1
                colBackgroundHover: Appearance.colors.colLayer1Hover
                colBackgroundToggled: Appearance.colors.colSecondaryContainer
                colBackgroundToggledHover: Appearance.colors.colSecondaryContainerHover
                onClicked: Config.store.sportsLeague = modelData.id
                StyledText { id: lgText; anchors.centerIn: parent; text: lg.modelData.n; font.pixelSize: Appearance.font.pixelSize.smaller
                    color: lg.toggled ? Appearance.colors.colOnSecondaryContainer : Appearance.colors.colOnLayer1 }
            }
        }
    }

    // ------------------------------------------------ 탭 + 날짜
    Item {
        id: bar
        y: leagueFlow.height + 10
        width: parent.width
        height: 38
        Row {
            spacing: 4
            Repeater {
                model: [{ k: "matches", t: "경기", i: "sports_soccer" }, { k: "table", t: "순위", i: "leaderboard" }]
                delegate: RippleButton {
                    id: tb
                    required property var modelData
                    implicitHeight: 36; implicitWidth: tbRow.implicitWidth + 26; buttonRadius: 18
                    toggled: root.tab === modelData.k
                    colBackgroundHover: Appearance.colors.colLayer1Hover
                    colBackgroundToggled: Appearance.colors.colPrimary
                    colBackgroundToggledHover: Appearance.colors.colPrimaryHover
                    onClicked: root.tab = modelData.k
                    Row {
                        id: tbRow
                        anchors.centerIn: parent
                        spacing: 6
                        MaterialSymbol { anchors.verticalCenter: parent.verticalCenter; text: tb.modelData.i; iconSize: 18; color: tb.toggled ? Appearance.colors.colOnPrimary : Appearance.colors.colOnLayer0 }
                        StyledText { anchors.verticalCenter: parent.verticalCenter; text: tb.modelData.t; color: tb.toggled ? Appearance.colors.colOnPrimary : Appearance.colors.colOnLayer0 }
                    }
                }
            }
        }
        Row {
            visible: root.tab === "matches"
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2
            RippleButton { implicitWidth: 32; implicitHeight: 32; buttonRadius: 16; colBackgroundHover: Appearance.colors.colLayer1Hover
                onClicked: root.dayShift -= 1
                MaterialSymbol { anchors.centerIn: parent; text: "chevron_left"; iconSize: 22; color: Appearance.colors.colOnLayer0 } }
            RippleButton {
                implicitHeight: 32; implicitWidth: dayText.implicitWidth + 20; buttonRadius: 16
                colBackgroundHover: Appearance.colors.colLayer1Hover
                tooltip: "오늘로"
                onClicked: root.dayShift = 0
                StyledText { id: dayText; anchors.centerIn: parent
                    text: root.dayShift === 0 ? "오늘" : root.dayShift === -1 ? "어제" : root.dayShift === 1 ? "내일" : root.day.toLocaleDateString(Qt.locale("ko_KR"), "M월 d일 (ddd)")
                    color: Appearance.colors.colOnLayer0 }
            }
            RippleButton { implicitWidth: 32; implicitHeight: 32; buttonRadius: 16; colBackgroundHover: Appearance.colors.colLayer1Hover
                onClicked: root.dayShift += 1
                MaterialSymbol { anchors.centerIn: parent; text: "chevron_right"; iconSize: 22; color: Appearance.colors.colOnLayer0 } }
        }
    }

    // ------------------------------------------------ 경기 목록
    ListView {
        id: matchList
        visible: root.tab === "matches"
        y: bar.y + bar.height + 8
        width: parent.width
        height: parent.height - y
        clip: true
        spacing: 6
        model: root.matches
        delegate: Rectangle {
            id: mc
            required property var modelData
            readonly property bool live: modelData.state === "in"
            readonly property bool done: modelData.state === "post"
            width: matchList.width
            height: 76
            radius: Appearance.rounding.normal
            color: live ? Appearance.colors.colSecondaryContainer : Appearance.colors.colLayer1
            // 홈
            Column {
                x: 10; width: (parent.width - 110) / 2
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4
                Image { anchors.horizontalCenter: parent.horizontalCenter; width: 30; height: 30; sourceSize: Qt.size(60, 60); source: mc.modelData.homeLogo; asynchronous: true }
                StyledText { width: parent.width; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight; text: mc.modelData.homeName
                    font.pixelSize: Appearance.font.pixelSize.smaller; font.weight: mc.modelData.homeWin ? Font.Bold : Font.Normal; color: Appearance.colors.colOnLayer1 }
            }
            // 점수 / 시간
            Column {
                anchors.centerIn: parent
                width: 90
                StyledText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: mc.modelData.state === "pre" ? mc.modelData.time : mc.modelData.homeScore + " : " + mc.modelData.awayScore
                    font.pixelSize: Appearance.font.pixelSize.huge
                    font.weight: Font.Bold
                    font.features: { "tnum": 1 }
                    color: mc.live ? Appearance.colors.colPrimary : Appearance.colors.colOnLayer1
                }
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: stText.implicitWidth + 14; height: stText.implicitHeight + 4; radius: height / 2
                    color: mc.live ? Appearance.colors.colError : "transparent"
                    StyledText { id: stText; anchors.centerIn: parent
                        text: mc.live ? mc.modelData.detail : mc.done ? "종료" : "예정"
                        font.pixelSize: Appearance.font.pixelSize.smallest + 1
                        color: mc.live ? Appearance.colors.colOnError : Appearance.colors.colSubtext }
                }
            }
            // 원정
            Column {
                anchors.right: parent.right; anchors.rightMargin: 10
                width: (parent.width - 110) / 2
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4
                Image { anchors.horizontalCenter: parent.horizontalCenter; width: 30; height: 30; sourceSize: Qt.size(60, 60); source: mc.modelData.awayLogo; asynchronous: true }
                StyledText { width: parent.width; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight; text: mc.modelData.awayName
                    font.pixelSize: Appearance.font.pixelSize.smaller; font.weight: mc.modelData.awayWin ? Font.Bold : Font.Normal; color: Appearance.colors.colOnLayer1 }
            }
        }
        ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
    }

    // ------------------------------------------------ 순위표
    Rectangle {
        id: tableHead
        visible: root.tab === "table"
        y: bar.y + bar.height + 8
        width: parent.width; height: 30
        radius: Appearance.rounding.small
        color: Appearance.colors.colLayer2
        Row {
            x: 8; anchors.verticalCenter: parent.verticalCenter
            StyledText { width: 26; text: "#"; font.pixelSize: Appearance.font.pixelSize.smaller; color: Appearance.colors.colSubtext }
            StyledText { width: tableHead.width - 26 - 30 * 6 - 16; text: "팀"; font.pixelSize: Appearance.font.pixelSize.smaller; color: Appearance.colors.colSubtext }
            Repeater {
                model: ["경기", "승", "무", "패", "득실", "승점"]
                delegate: StyledText { required property string modelData; width: 30; horizontalAlignment: Text.AlignHCenter; text: modelData
                    font.pixelSize: Appearance.font.pixelSize.smallest + 1; color: Appearance.colors.colSubtext }
            }
        }
    }
    ListView {
        id: tableList
        visible: root.tab === "table"
        y: tableHead.y + tableHead.height + 4
        width: parent.width
        height: parent.height - y
        clip: true
        model: root.table
        delegate: Item {
            id: tr
            required property var modelData
            required property int index
            width: tableList.width
            height: modelData.header !== undefined ? 30 : 34
            StyledText {
                visible: tr.modelData.header !== undefined
                x: 8; anchors.verticalCenter: parent.verticalCenter
                text: tr.modelData.header || ""
                font.weight: Font.DemiBold
                color: Appearance.colors.colPrimary
            }
            Rectangle {
                visible: tr.modelData.header === undefined
                anchors.fill: parent
                color: tr.index % 2 ? "transparent" : ColorUtils.transparentize(Appearance.colors.colLayer1, 0.4)
                radius: Appearance.rounding.verysmall
                Row {
                    x: 8; anchors.verticalCenter: parent.verticalCenter
                    StyledText { width: 26; text: tr.modelData.rank || ""; font.weight: Font.DemiBold; color: Appearance.colors.colOnLayer1 }
                    Row {
                        width: tableList.width - 26 - 30 * 6 - 16
                        spacing: 6
                        Image { anchors.verticalCenter: parent.verticalCenter; width: 20; height: 20; sourceSize: Qt.size(40, 40); source: tr.modelData.logo || ""; asynchronous: true }
                        StyledText { anchors.verticalCenter: parent.verticalCenter; width: parent.width - 26; elide: Text.ElideRight; text: tr.modelData.name || ""
                            font.pixelSize: Appearance.font.pixelSize.smaller; color: Appearance.colors.colOnLayer1 }
                    }
                    Repeater {
                        model: [tr.modelData.p, tr.modelData.w, tr.modelData.dr, tr.modelData.l, tr.modelData.gd, tr.modelData.pts]
                        delegate: StyledText { required property var modelData; required property int index; width: 30; horizontalAlignment: Text.AlignHCenter
                            text: modelData === undefined ? "" : String(modelData); font.pixelSize: Appearance.font.pixelSize.smaller
                            font.weight: index === 5 ? Font.Bold : Font.Normal
                            font.features: { "tnum": 1 }
                            color: Appearance.colors.colOnLayer1 }
                    }
                }
            }
        }
        ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
    }

    StyledText {
        anchors.centerIn: parent
        visible: root.status !== ""
        text: root.status
        color: Appearance.colors.colSubtext
    }
}
