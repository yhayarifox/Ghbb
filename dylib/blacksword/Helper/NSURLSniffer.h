#pragma once
// ============================================================
//  NSURLSniffer — logs every NSURLSession task the game creates
//  (HTTP/HTTPS requests: GGP reports, DataDome, Firebase, APIs)
// ============================================================
#import <Foundation/Foundation.h>
#include <objc/runtime.h>
#include "Sniffer.h"

static inline void NSURLSniffer_LogObj(id obj, const char *tag) {
    @try {
        NSURL *url = nil;
        if ([obj isKindOfClass:[NSURL class]]) {
            url = (NSURL *)obj;
        } else if ([obj respondsToSelector:@selector(URL)]) {
            url = [obj URL];
        }
        NSString *s = url.absoluteString;
        if (!s) return;
        NSString *method = @"GET";
        if ([obj respondsToSelector:@selector(HTTPMethod)]) {
            NSString *m = [obj HTTPMethod];
            if (m) method = m;
        }
        char buf[150];
        snprintf(buf, sizeof(buf), "%s %s %.110s", tag, method.UTF8String, s.UTF8String);
        Sniffer_Push("%s", buf);
    } @catch (...) {}
}

static IMP o_dataTaskReq, o_dataTaskReqH, o_upTaskData, o_upTaskDataH,
            o_upTaskFile, o_upTaskFileH, o_upTaskStream, o_downTaskReq,
            o_downTaskReqH, o_dataTaskURL, o_dataTaskURLH, o_downTaskURL,
            o_downTaskURLH, o_bgSessionDataTask;

static id h_dataTaskWithRequest(id s, SEL c, id r){NSURLSniffer_LogObj(r,"HTTP");return ((id(*)(id,SEL,id))o_dataTaskReq)(s,c,r);}
static id h_dataTaskWithRequestCH(id s, SEL c, id r, id h){NSURLSniffer_LogObj(r,"HTTP");return ((id(*)(id,SEL,id,id))o_dataTaskReqH)(s,c,r,h);}
static id h_uploadTaskWithRequestFromData(id s, SEL c, id r, id d){NSURLSniffer_LogObj(r,"HTTP");return ((id(*)(id,SEL,id,id))o_upTaskData)(s,c,r,d);}
static id h_uploadTaskWithRequestFromDataCH(id s, SEL c, id r, id d, id h){NSURLSniffer_LogObj(r,"HTTP");return ((id(*)(id,SEL,id,id,id))o_upTaskDataH)(s,c,r,d,h);}
static id h_uploadTaskWithRequestFromFile(id s, SEL c, id r, id f){NSURLSniffer_LogObj(r,"HTTP");return ((id(*)(id,SEL,id,id))o_upTaskFile)(s,c,r,f);}
static id h_uploadTaskWithRequestFromFileCH(id s, SEL c, id r, id f, id h){NSURLSniffer_LogObj(r,"HTTP");return ((id(*)(id,SEL,id,id,id))o_upTaskFileH)(s,c,r,f,h);}
static id h_uploadTaskWithStreamedRequest(id s, SEL c, id r){NSURLSniffer_LogObj(r,"HTTP");return ((id(*)(id,SEL,id))o_upTaskStream)(s,c,r);}
static id h_downloadTaskWithRequest(id s, SEL c, id r){NSURLSniffer_LogObj(r,"HTTP");return ((id(*)(id,SEL,id))o_downTaskReq)(s,c,r);}
static id h_downloadTaskWithRequestCH(id s, SEL c, id r, id h){NSURLSniffer_LogObj(r,"HTTP");return ((id(*)(id,SEL,id,id))o_downTaskReqH)(s,c,r,h);}
static id h_dataTaskWithURL(id s, SEL c, id u){NSURLSniffer_LogObj(u,"HTTP");return ((id(*)(id,SEL,id))o_dataTaskURL)(s,c,u);}
static id h_dataTaskWithURLCH(id s, SEL c, id u, id h){NSURLSniffer_LogObj(u,"HTTP");return ((id(*)(id,SEL,id,id))o_dataTaskURLH)(s,c,u,h);}
static id h_downloadTaskWithURL(id s, SEL c, id u){NSURLSniffer_LogObj(u,"HTTP");return ((id(*)(id,SEL,id))o_downTaskURL)(s,c,u);}
static id h_downloadTaskWithURLCH(id s, SEL c, id u, id h){NSURLSniffer_LogObj(u,"HTTP");return ((id(*)(id,SEL,id,id))o_downTaskURLH)(s,c,u,h);}

static void NSURLSniffer_Swizzle(Class cls, const char *selName, IMP repl, IMP *origSlot) {
    SEL sel = sel_registerName(selName);
    Method m = class_getInstanceMethod(cls, sel);
    if (!m) return;
    *origSlot = method_getImplementation(m);
    method_setImplementation(m, repl);
}

static void NSURLSniffer_Install() {
    static bool done = false;
    if (done) return;
    done = true;
    Class cls = NSClassFromString(@"NSURLSession");
    if (!cls) return;

    NSURLSniffer_Swizzle(cls, "dataTaskWithRequest:",                          (IMP)h_dataTaskWithRequest,            &o_dataTaskReq);
    NSURLSniffer_Swizzle(cls, "dataTaskWithRequest:completionHandler:",       (IMP)h_dataTaskWithRequestCH,          &o_dataTaskReqH);
    NSURLSniffer_Swizzle(cls, "uploadTaskWithRequest:fromData:",              (IMP)h_uploadTaskWithRequestFromData,  &o_upTaskData);
    NSURLSniffer_Swizzle(cls, "uploadTaskWithRequest:fromData:completionHandler:", (IMP)h_uploadTaskWithRequestFromDataCH, &o_upTaskDataH);
    NSURLSniffer_Swizzle(cls, "uploadTaskWithRequest:fromFile:",              (IMP)h_uploadTaskWithRequestFromFile,  &o_upTaskFile);
    NSURLSniffer_Swizzle(cls, "uploadTaskWithRequest:fromFile:completionHandler:", (IMP)h_uploadTaskWithRequestFromFileCH, &o_upTaskFileH);
    NSURLSniffer_Swizzle(cls, "uploadTaskWithStreamedRequest:",               (IMP)h_uploadTaskWithStreamedRequest,  &o_upTaskStream);
    NSURLSniffer_Swizzle(cls, "downloadTaskWithRequest:",                     (IMP)h_downloadTaskWithRequest,        &o_downTaskReq);
    NSURLSniffer_Swizzle(cls, "downloadTaskWithRequest:completionHandler:",   (IMP)h_downloadTaskWithRequestCH,      &o_downTaskReqH);
    NSURLSniffer_Swizzle(cls, "dataTaskWithURL:",                             (IMP)h_dataTaskWithURL,                &o_dataTaskURL);
    NSURLSniffer_Swizzle(cls, "dataTaskWithURL:completionHandler:",           (IMP)h_dataTaskWithURLCH,              &o_dataTaskURLH);
    NSURLSniffer_Swizzle(cls, "downloadTaskWithURL:",                         (IMP)h_downloadTaskWithURL,            &o_downTaskURL);
    NSURLSniffer_Swizzle(cls, "downloadTaskWithURL:completionHandler:",       (IMP)h_downloadTaskWithURLCH,          &o_downTaskURLH);
}
