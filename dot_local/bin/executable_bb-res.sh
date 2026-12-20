#!/bin/bash

file=$1
folder=$2

cat $file | grep -i '\[asn\]' | cut -f2 > asn.bb
cat $file | grep -i '\[code_repository\]' | cut -f2  > code_repo.bb
cat $file | grep -i '\[dns_name\]' | cut -f2 > dns_name.bb
cat $file | grep -i '\[finding\]' | cut -f2 > finding.bb
cat $file | grep -i '\[open_tcp_port\]' | cut -f2 > open_port.bb
cat $file | grep -i '\[org_stub\]' | cut -f2 > org_stub.bb
cat $file | grep -i '\[protocol\]' | cut -f2 > proto.bb
cat $file | grep -i '\[scan\]' | cut -f2 > scan.bb
cat $file | grep -i '\[social\]' | cut -f2 > social.bb
cat $file | grep -i '\[storage_bucket\]' | cut -f2 > bucket.bb
cat $file | grep -i '\[technology\]' | cut -f2 > tech.bb
cat $file | grep -i '\[url_hint\]' | cut -f2 > url_hint.bb
cat $file | grep -i '\[url\]' | cut -f2 > url.bb
cat $file | grep -i '\[vulnerability\]' | cut -f2 > vuln.bb

mkdir -p $2
mv *.bb $2/
