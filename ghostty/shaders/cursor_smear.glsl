// 커서가 크게 움직이면 지나간 길에 잠깐 꼬리를 그린다 (zed 의 커서 애니메이션 비슷하게).
// ghostty 1.2 부터 셰이더에 커서 위치(iCurrentCursor · iPreviousCursor)와 바뀐 시각(iTimeCursorChange)이 들어온다.
// 좌표는 Shadertoy 와 같다: 원점이 왼쪽 아래, y 가 위로 커진다. 커서 xy 는 왼쪽 위 꼭짓점, zw 는 폭과 높이.
//
// 꼬리 모양: 이전 커서 자리에서 지금 자리로 커서 상자를 끌고 간 자국(상자 ⊕ 선분).
// 꼬리 끝이 ease-out 으로 머리를 따라잡으며 줄어든다.

const float DURATION = 0.15; // 꼬리가 사라지는 시간(초)
const float OPACITY = 0.65; // 꼬리 진하기
const float MIN_LINES = 1.0; // 이 줄 수보다 짧게 움직이면 꼬리 없음. 타이핑 한 칸마다 번쩍이지 않게

// 선분 a→b 가 중심 p, 반폭 h 인 상자를 지나는가 (slab 검사)
bool segmentHitsBox(vec2 a, vec2 b, vec2 p, vec2 h) {
    vec2 d = b - a;
    float t0 = 0.0;
    float t1 = 1.0;
    for (int i = 0; i < 2; i++) {
        if (abs(d[i]) < 1e-4) {
            if (abs(a[i] - p[i]) > h[i]) return false;
        } else {
            float u = (p[i] - h[i] - a[i]) / d[i];
            float v = (p[i] + h[i] - a[i]) / d[i];
            t0 = max(t0, min(u, v));
            t1 = min(t1, max(u, v));
        }
    }
    return t0 <= t1;
}

float easeOutCubic(float x) {
    float y = 1.0 - x;
    return 1.0 - y * y * y;
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = fragCoord / iResolution.xy;
    vec4 term = texture(iChannel0, uv);
    fragColor = term;

    vec4 cur = iCurrentCursor;
    vec4 prev = iPreviousCursor;
    // 처음 뜰 때는 이전 커서가 비어 있다 (0,0 에서 꼬리가 날아오지 않게)
    if (prev.z <= 0.0 || cur.z <= 0.0) return;

    float t = (iTime - iTimeCursorChange) / DURATION;
    if (t >= 1.0) return;

    vec2 half_ = cur.zw * 0.5;
    vec2 head = cur.xy + vec2(half_.x, -half_.y); // 커서 중심
    vec2 from = prev.xy + vec2(prev.z, -prev.w) * 0.5;
    if (distance(head, from) < cur.w * MIN_LINES) return;

    // 지금 커서 칸은 ghostty 가 그린 그대로 둔다 (반전 커서 위 글자를 가리지 않게)
    vec2 q = abs(fragCoord - head);
    if (q.x <= half_.x && q.y <= half_.y) return;

    vec2 tail = mix(from, head, easeOutCubic(clamp(t, 0.0, 1.0)));

    // 가장자리가 계단지지 않게 한 픽셀을 2x2 로 나눠 덮인 비율을 잰다
    float cover = 0.0;
    for (int i = 0; i < 4; i++) {
        vec2 o = vec2(float(i % 2), float(i / 2)) * 0.5 - 0.25;
        if (segmentHitsBox(tail, head, fragCoord + o, half_)) cover += 0.25;
    }
    if (cover <= 0.0) return;

    float a = cover * OPACITY;
    fragColor = vec4(mix(term.rgb, iCurrentCursorColor.rgb, a), max(term.a, a));
}
