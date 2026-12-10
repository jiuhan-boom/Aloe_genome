import sys
import re

def filter_gtf_by_score(input_file, output_file, min_score=0.4):
    # 首先找出满足score条件的转录本
    keep_transcripts = set()
    
    with open(input_file, 'r') as f:
        line_num = 0
        for line in f:
            line_num += 1
            if line.startswith('#') or not line.strip():
                continue
            fields = line.strip().split('\t')
            if len(fields) < 9:
                continue
            
            feature_type = fields[2]
            score = fields[5]
            
            if feature_type == 'transcript' and score != '.':
                try:
                    score_value = float(score)
                    if score_value >= min_score:
                        # 提取transcript_id
                        attributes = fields[8]
                        transcript_match = re.search(r'transcript_id "([^"]+)"', attributes)
                        if transcript_match:
                            transcript_id = transcript_match.group(1)
                            keep_transcripts.add(transcript_id)
                            print(f"Keeping transcript: {transcript_id} (score: {score_value})")
                except ValueError as e:
                    print(f"Line {line_num}: Error parsing score '{score}': {e}")
                    continue
    
    print(f"Total transcripts to keep: {len(keep_transcripts)}")
    
    if len(keep_transcripts) == 0:
        print("No transcripts meet the criteria!")
        return
    
    # 写入满足条件的完整记录
    with open(input_file, 'r') as infile, open(output_file, 'w') as outfile:
        kept_lines = 0
        for line in infile:
            if line.startswith('#'):
                outfile.write(line)
                kept_lines += 1
                continue
            
            if not line.strip():
                outfile.write(line)
                kept_lines += 1
                continue
                
            fields = line.strip().split('\t')
            if len(fields) < 9:
                outfile.write(line)
                kept_lines += 1
                continue
            
            # 检查是否属于要保留的转录本
            attributes = fields[8]
            
            # 检查所有类型的行（transcript, exon, CDS, etc.）
            transcript_match = re.search(r'transcript_id "([^"]+)"', attributes)
            
            if transcript_match and transcript_match.group(1) in keep_transcripts:
                outfile.write(line)
                kept_lines += 1
            
        print(f"Total lines written: {kept_lines}")

if __name__ == "__main__":
    filter_gtf_by_score('braker.gtf', 'filtered_braker.gtf', 0.4)
