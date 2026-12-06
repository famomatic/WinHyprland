// end4 Anime (booru) 페이지의 YASB 이식본: 애니 그림 검색. GPL-3.0
// 이 이식판은 전체 연령(safe / general) 그림만 보여 준다: 검색어에 등급 태그를 붙이고, 받은 결과도 한 번 더 거른다.
// 그림을 누르면 원본 페이지가 브라우저로 열린다.
import QtQuick
import QtQuick.Controls
import "../../end4"

Item {
    id: root
    property bool active: false
    readonly property var providers: ({
        "yandere": { n: "yande.re", safeTag: "rating:safe",
            url: (tags, page) => "https://yande.re/post.json?limit=30&page=" + page + "&tags=" + encodeURIComponent(tags),
            map: d => (Array.isArray(d) ? d : []).map(i => ({ preview: i.preview_url, sample: i.sample_url, page: "https://yande.re/post/show/" + i.id, w: i.width, h: i.height, rating: i.rating, tags: i.tags })) },
        "konachan": { n: "Konachan", safeTag: "rating:safe",
            url: (tags, page) => "https://konachan.net/post.json?limit=30&page=" + page + "&tags=" + encodeURIComponent(tags),
            map: d => (Array.isArray(d) ? d : []).map(i => ({ preview: i.preview_url, sample: i.sample_url, page: "https://konachan.net/post/show/" + i.id, w: i.width, h: i.height, rating: i.rating, tags: i.tags })) },
        "danbooru": { n: "Danbooru", safeTag: "rating:general",
            url: (tags, page) => "https://danbooru.donmai.us/posts.json?limit=30&page=" + page + "&tags=" + encodeURIComponent(tags),
            map: d => (Array.isArray(d) ? d : []).filter(i => i.preview_file_url).map(i => ({ preview: i.preview_file_url, sample: i.large_file_url || i.file_url, page: "https://danbooru.donmai.us/posts/" + i.id, w: i.image_width, h: i.image_height, rating: i.rating === "g" ? "s" : i.rating, tags: i.tag_string })) },
        "waifu": { n: "waifu.im", safeTag: "",
            url: (tags, page) => "https://api.waifu.im/images?PageSize=30&IsNsfw=False"
                + tags.trim().split(/\s+/).filter(t => t !== "").map(t => "&IncludedTags=" + encodeURIComponent(t.toLowerCase())).join(""),
            map: d => ((d && d.items) || []).filter(i => !i.isNsfw).map(i => ({ preview: i.sample_url || i.url, sample: i.url, page: i.source || i.url, w: i.width, h: i.height, rating: "s", tags: (i.tags || []).map(t => t.name).join(" ") })) }
    })
    readonly property string provider: providers[Config.store.animeProvider] ? Config.store.animeProvider : "yandere"
    property var results: []
    property int pageNo: 1
    property string status: "태그를 입력하고 Enter (비우면 최신 그림)"
    property int reqId: 0

    function focusInput() { tagField.forceActiveFocus() }
    function search(page) {
        const p = providers[provider]
        pageNo = page
        const user = Config.store.animeTags.trim().split(/\s+/).filter(t => t !== "" && !/^rating:/i.test(t) && !/^-?rating/i.test(t)).join(" ")
        const tags = (user + " " + p.safeTag).trim()
        const id = ++reqId
        status = "찾는 중..."
        const x = new XMLHttpRequest()
        x.onreadystatechange = () => {
            if (x.readyState !== XMLHttpRequest.DONE || id !== reqId) return
            let d = null
            try { d = JSON.parse(x.responseText) } catch (e) { d = null }
            if (x.status !== 200 || !d) { status = x.status === 0 ? "연결하지 못했어요" : "결과를 못 받았어요 (" + x.status + ")"; results = []; return }
            // 등급을 한 번 더 거른다: s(safe) / g(general) 만
            results = p.map(d).filter(i => i.preview && (i.rating === "s" || i.rating === "g"))
            status = results.length === 0 ? "결과가 없어요" : ""
        }
        x.open("GET", p.url(tags, page))
        x.send()
    }
    onActiveChanged: if (active && results.length === 0) search(1)

    // ------------------------------------------------ 제공처
    Row {
        id: provRow
        spacing: 6
        Repeater {
            model: ["yandere", "konachan", "danbooru", "waifu"]
            delegate: RippleButton {
                id: pv
                required property string modelData
                implicitHeight: 30; implicitWidth: pvText.implicitWidth + 22; buttonRadius: 15
                toggled: root.provider === modelData
                colBackground: Appearance.colors.colLayer1
                colBackgroundHover: Appearance.colors.colLayer1Hover
                colBackgroundToggled: Appearance.colors.colSecondaryContainer
                colBackgroundToggledHover: Appearance.colors.colSecondaryContainerHover
                onClicked: { Config.store.animeProvider = modelData; root.search(1) }
                StyledText { id: pvText; anchors.centerIn: parent; text: root.providers[pv.modelData].n; font.pixelSize: Appearance.font.pixelSize.smaller
                    color: pv.toggled ? Appearance.colors.colOnSecondaryContainer : Appearance.colors.colOnLayer1 }
            }
        }
    }
    StyledText {
        id: safeNote
        y: provRow.height + 4
        text: "전체 연령 그림만 보여요"
        font.pixelSize: Appearance.font.pixelSize.smallest + 1
        color: Appearance.colors.colSubtext
    }

    // ------------------------------------------------ 검색
    Rectangle {
        id: searchBox
        y: safeNote.y + safeNote.height + 6
        width: parent.width
        height: 42
        radius: 21
        color: Appearance.colors.colLayer1
        border.width: tagField.activeFocus ? 2 : 0
        border.color: Appearance.colors.colPrimary
        MaterialSymbol { x: 14; anchors.verticalCenter: parent.verticalCenter; text: "sell"; iconSize: 20; color: Appearance.colors.colSubtext }
        TextField {
            id: tagField
            x: 42; width: parent.width - 130
            anchors.verticalCenter: parent.verticalCenter
            text: Config.store.animeTags
            placeholderText: root.provider === "waifu" ? "태그 하나 (예: maid)" : "태그 (예: landscape scenery)"
            placeholderTextColor: Appearance.colors.colSubtext
            color: Appearance.colors.colOnLayer1
            background: null
            onAccepted: { Config.store.animeTags = text; root.search(1) }
        }
        Row {
            anchors.right: parent.right; anchors.rightMargin: 5
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2
            RippleButton {
                visible: root.provider !== "waifu"
                implicitWidth: 32; implicitHeight: 32; buttonRadius: 16
                enabled_: root.pageNo > 1
                colBackgroundHover: Appearance.colors.colLayer1Hover
                tooltip: "이전 쪽"
                onClicked: root.search(root.pageNo - 1)
                MaterialSymbol { anchors.centerIn: parent; text: "chevron_left"; iconSize: 20; color: Appearance.colors.colOnLayer1 }
            }
            RippleButton {
                implicitWidth: 32; implicitHeight: 32; buttonRadius: 16
                colBackground: Appearance.colors.colPrimary
                colBackgroundHover: Appearance.colors.colPrimaryHover
                tooltip: root.provider === "waifu" ? "새로" : "다음 쪽"
                onClicked: { Config.store.animeTags = tagField.text; root.search(root.provider === "waifu" ? 1 : root.pageNo + 1) }
                MaterialSymbol { anchors.centerIn: parent; text: root.provider === "waifu" ? "sync" : "chevron_right"; iconSize: 20; color: Appearance.colors.colOnPrimary }
            }
        }
    }

    // ------------------------------------------------ 결과 (2열)
    Flickable {
        id: flick
        y: searchBox.y + searchBox.height + 10
        width: parent.width
        height: parent.height - y
        clip: true
        contentHeight: Math.max(colA.height, colB.height)
        ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
        readonly property real colW: (width - 8) / 2
        // 높이가 다른 그림을 두 열에 번갈아 쌓는다 (짧은 쪽에)
        readonly property var split: {
            const a = [], b = []
            let ha = 0, hb = 0
            for (const r of root.results) {
                const h = r.w && r.h ? colW * r.h / r.w : colW
                if (ha <= hb) { a.push(r); ha += h + 8 } else { b.push(r); hb += h + 8 }
            }
            return [a, b]
        }
        Column {
            id: colA
            width: flick.colW
            spacing: 8
            Repeater { model: flick.split[0]; delegate: imgDelegate }
        }
        Column {
            id: colB
            x: flick.colW + 8
            width: flick.colW
            spacing: 8
            Repeater { model: flick.split[1]; delegate: imgDelegate }
        }
    }
    Component {
        id: imgDelegate
        Rectangle {
            id: card
            required property var modelData
            width: flick.colW
            height: modelData.w && modelData.h ? width * modelData.h / modelData.w : width
            radius: Appearance.rounding.small
            color: Appearance.colors.colLayer1
            clip: true
            Image {
                anchors.fill: parent
                source: card.modelData.preview
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                opacity: status === Image.Ready ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: 250 } }
            }
            MouseArea {
                id: im
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: (e) => Qt.openUrlExternally(e.button === Qt.RightButton ? card.modelData.sample : card.modelData.page)
            }
            Rectangle {
                anchors.bottom: parent.bottom
                width: parent.width; height: 24
                visible: im.containsMouse
                color: ColorUtils.transparentize("#000000", 0.4)
                StyledText { x: 6; width: parent.width - 12; anchors.verticalCenter: parent.verticalCenter; elide: Text.ElideRight
                    text: "왼쪽: 페이지 / 오른쪽: 큰 그림"; font.pixelSize: Appearance.font.pixelSize.smallest + 1; color: "#ffffff" }
            }
        }
    }

    StyledText {
        anchors.horizontalCenter: parent.horizontalCenter
        y: flick.y + 40
        visible: root.status !== ""
        text: root.status
        color: Appearance.colors.colSubtext
    }
}
