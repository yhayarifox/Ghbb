#pragma once
// ============================================================
//  SNIFFER — on-screen network/protocol log overlay
//  Captures outgoing lobby/chat/RUDP sends + incoming dispatch cmds.
// ============================================================
#include <cstdio>
#include <cstdarg>
#include <cstring>
#include <mutex>
#include <ctime>

#define SNIFFER_CAP 240
#define SNIFFER_VIEW 12

struct SnifferEntry {
    char text[160];
    float time;
};

static SnifferEntry g_sniffer[SNIFFER_CAP];
static int g_snifferHead = 0;
static int g_snifferCount = 0;
static std::mutex g_snifferMtx;
static bool g_snifferInit = false;

static void Sniffer_Push(const char *fmt, ...) {
    if (!g_snifferInit) return;
    char buf[160];
    va_list ap;
    va_start(ap, fmt);
    vsnprintf(buf, sizeof(buf), fmt, ap);
    va_end(ap);

    std::lock_guard<std::mutex> lk(g_snifferMtx);
    SnifferEntry &e = g_sniffer[g_snifferHead];
    strncpy(e.text, buf, sizeof(e.text) - 1);
    e.text[sizeof(e.text) - 1] = 0;
    e.time = (float)clock() / (float)CLOCKS_PER_SEC;
    g_snifferHead = (g_snifferHead + 1) % SNIFFER_CAP;
    if (g_snifferCount < SNIFFER_CAP) g_snifferCount++;
}

static inline void Sniffer_Init() { g_snifferInit = true; }

// Called every frame from the render loop — draws the overlay window.
static void Sniffer_Draw() {
    if (!g_snifferInit) return;

    ImGui::SetNextWindowPos(ImVec2(10, 10), ImGuiCond_FirstUseEver);
    ImGui::SetNextWindowSize(ImVec2(460, 210), ImGuiCond_FirstUseEver);
    ImGui::SetNextWindowBgAlpha(0.72f);

    if (ImGui::Begin("SNIFFER##rioss", nullptr,
                     ImGuiWindowFlags_NoCollapse | ImGuiWindowFlags_NoSavedSettings)) {
        std::lock_guard<std::mutex> lk(g_snifferMtx);
        int n = g_snifferCount;
        int start = (g_snifferHead - n + SNIFFER_CAP) % SNIFFER_CAP;
        int shown = n < SNIFFER_VIEW ? n : SNIFFER_VIEW;
        int first = (g_snifferHead - shown + SNIFFER_CAP) % SNIFFER_CAP;

        ImDrawList *dl = ImGui::GetWindowDrawList();
        ImVec2 wp = ImGui::GetWindowPos();
        float y = wp.y + ImGui::GetCursorPosY() + 4.0f;

        for (int i = 0; i < shown; i++) {
            int idx = (first + i) % SNIFFER_CAP;
            const char *t = g_sniffer[idx].text;
            ImU32 col = IM_COL32(120, 255, 140, 255);
            if (strstr(t, "BLOCK") || strstr(t, "DROP") || strstr(t, "FFANTI"))
                col = IM_COL32(255, 120, 120, 255);
            else if (strstr(t, "RECV"))
                col = IM_COL32(140, 190, 255, 255);
            dl->AddText(ImVec2(wp.x + 10, y), col, t);
            y += 15.0f;
        }
        if (n > shown) {
            char more[48];
            snprintf(more, sizeof(more), "... +%d older", n - shown);
            dl->AddText(ImVec2(wp.x + 10, y), IM_COL32(160, 160, 160, 255), more);
        }
    }
    ImGui::End();
}
